#!/usr/bin/env python3
"""Contract smoke tests only; no external calls or production code. Run: python reference_checks.py"""
from pathlib import Path
import json, unittest, copy, re
from jsonschema import Draft202012Validator, FormatChecker
ROOT=Path(__file__).resolve().parent
def load(n):return json.loads((ROOT/n).read_text(encoding='utf-8'))
C=load('questionnaire.v3.2.json'); A=load('answer.schema.json'); P=load('profile.schema.json')
Q={x['id']:x for x in C['questions']}; V=Draft202012Validator(A,format_checker=FormatChecker())

def route(mode, dept_names=(), confirmed=False, authority_cleared=True):
    if not confirmed or not authority_cleared or mode not in C['scope_modes']:return 'AWAITING_SCOPE',None
    if mode=='COMPANY':return 'B01','COMPANY'
    names=[x.strip() for x in dept_names]
    if not names or not all(names) or len(set(x.casefold() for x in names))!=len(names):return 'AWAITING_SCOPE',None
    return 'B01','DEPARTMENT' if len(names)==1 else 'DEPARTMENT_MULTI'

def next_id(qid):
    seq=C['section_sequences']['B'];idx=seq.index(qid)
    return seq[idx+1] if idx+1<len(seq) else 'AB_COMPLETE'

def validate_answer(a):
    V.validate(a); q=Q[a['question_id']];variant=a['variant'];mode=a['scope_mode'];scope=a['scope_ids']
    if q['id'].startswith('B'):
        want='COMPANY' if mode=='COMPANY' else 'DEPARTMENT' if mode=='DEPARTMENT' and len(scope)==1 else 'DEPARTMENT_MULTI' if mode=='DEPARTMENT' and len(scope)>1 else None
        if variant!=want or not scope:raise ValueError('wrong assigned scope variant')
    v=q['variants'][variant]; selected=set(a['selected_option_ids']); options={o['id']:o for g in v['choice_groups'] for o in g['options']}
    if set(a['selected_option_labels'])!=selected:raise ValueError('selected labels must match selected IDs')
    if not set(a['other_text_by_option']).issubset({x for x in selected if options[x]['allows_other_text']}):raise ValueError('Other text must belong to selected Other')
    def visible(pred):
        return not pred or ('scope_mode' not in pred or mode==pred['scope_mode']) and ('selected' not in pred or pred['selected'] in selected)
    for group in v['choice_groups']:
        actual=[o for o in group['options'] if o['id'] in selected]
        if actual and not visible(group['visibility']):raise ValueError('hidden choice submitted')
        maximum=1 if group['selection_mode']=='single' else group['max_selections']
        if maximum is not None and len(actual)>maximum:raise ValueError('too many selections')
        if len(actual)>1 and any(x['exclusive'] for x in actual):raise ValueError('exclusive choice combined')
    for f in v['structured_inputs']:
        if f['id'] in a['structured_input_values'] and not visible(f['visibility']):raise ValueError('hidden field submitted')
    if a['clarification_used'] and q['clarification']['max']==0:raise ValueError('clarification not allowed')
    # Real system also checks authoritative assignment, revision, evidence IDs, registry and status transitions.
    return True

def example(qid='B11',variant='DEPARTMENT',selected=(),raw='We use NAV on the shop floor.',fields=None,status='answered'):
    vs=Q[qid]['variants'][variant];opts={x['id']:x['label'] for g in vs['choice_groups'] for x in g['options']}
    return {'answer_id':'example-1','revision':1,'question_id':qid,'questionnaire_version':C['version'],'engagement_id':'fictional-engagement','respondent_id':'fictional-manager','scope_mode':None if variant=='COMMON' else 'COMPANY' if variant=='COMPANY' else 'DEPARTMENT','scope_ids':[] if variant=='COMMON' else ['company-1'] if variant=='COMPANY' else ['dept-1','dept-2'] if variant=='DEPARTMENT_MULTI' else ['dept-1'],'variant':variant,'status':status,'language':'en','input_channels':['text','selection'] if selected else ['text'],'raw_answer':raw,'selected_option_ids':list(selected),'selected_option_labels':{x:opts.get(x,'Unknown') for x in selected},'other_text_by_option':{},'structured_input_values':{},'fields':fields or {},'field_evidence':[],'clarification_used':False,'extraction_status':'pending','saved_at':'2026-11-25T08:00:00+04:00'}

class ContractTests(unittest.TestCase):
    def test_configuration_integrity(self):
        self.assertEqual(len(C['sequence']),33);self.assertEqual(len(Q),33);self.assertEqual(C['sequence'],[q['id'] for q in C['questions']]);self.assertEqual(C['section_sequences']['A'],['A01','A02','A03']);self.assertEqual(C['section_sequences']['B'],[f'B{i:02}' for i in range(1,5)]+['B30']+[f'B{i:02}' for i in range(5,30)])
        labels={}
        for i,q in enumerate(C['questions'],1):
            self.assertEqual(q['position'],i);self.assertEqual(set(q['variants']),{'COMMON'} if q['id'].startswith('A') else {'COMPANY','DEPARTMENT','DEPARTMENT_MULTI'});self.assertTrue(q['capture_fields']);self.assertTrue(q['allow_voice']);self.assertTrue(q['allow_free_text'])
            for k,v in q['variants'].items():
                self.assertTrue(v['wording']);gids=[];oids=[]
                for g in v['choice_groups']:
                    gids.append(g['id']);self.assertTrue(g['optional']);self.assertIn(g['capture_target'],q['capture_fields'])
                    for o in g['options']:
                        oids.append(o['id']);self.assertTrue(o['label']);self.assertEqual(labels.setdefault(o['id'],o['label']),o['label'])
                self.assertEqual(len(gids),len(set(gids)));self.assertEqual(len(oids),len(set(oids)))
                self.assertEqual(len(v['structured_inputs']),len(set(f['id'] for f in v['structured_inputs'])))
                for f in v['structured_inputs']:self.assertIn(f['capture_target'],q['capture_fields'])
        self.assertFalse(C['part_c']['enabled']);self.assertFalse(C['part_c']['generation_allowed'])
    def test_schema_documents(self):
        Draft202012Validator.check_schema(A);Draft202012Validator.check_schema(P)
    def test_company_route(self):self.assertEqual(route('COMPANY',confirmed=True),('B01','COMPANY'))
    def test_department_route(self):self.assertEqual(route('DEPARTMENT',['Procurement'],True),('B01','DEPARTMENT'))
    def test_multiple_departments_route(self):self.assertEqual(route('DEPARTMENT',['Finance','Procurement'],True),('B01','DEPARTMENT_MULTI'))
    def test_scope_missing_or_pending(self):
        for args in [(None,(),True,True),('DEPARTMENT',(),True,True),('DEPARTMENT',[' '],True,True),('COMPANY',(),False,True),('COMPANY',(),True,False),('ROLE',(),True,True),('DEPARTMENT',['HR','hr'],True,True)]:self.assertEqual(route(*args),('AWAITING_SCOPE',None))
    def test_sequence_completion(self):
        self.assertEqual(next_id('B04'),'B30');self.assertEqual(next_id('B30'),'B05');self.assertEqual(next_id('B29'),'AB_COMPLETE')
    def test_all_variants_accept_text_only_and_skip(self):
        for q in Q.values():
            for variant in q['variants']:
                for status in ['answered','skipped','unknown','not_applicable','partial']:
                    x=example(q['id'],variant,raw='An example response' if status in ('answered','partial') else None,status=status);self.assertTrue(validate_answer(x))
    def test_choice_and_text(self):
        x=example(selected=['B11.core_apps.microsoft_dynamics_nav','B11.core_apps.other']);x['other_text_by_option']={'B11.core_apps.other':'Custom stock system'};self.assertTrue(validate_answer(x))
    def test_exclusive_choice(self):
        with self.assertRaises(ValueError):validate_answer(example(selected=['B11.core_apps.microsoft_dynamics_nav','B11.core_apps.no_dedicated_core_system']))
    def test_choice_cap(self):
        ids=[x['id'] for x in Q['B06']['variants']['DEPARTMENT']['choice_groups'][0]['options']][:4]
        with self.assertRaises(ValueError):validate_answer(example('B06',selected=ids))
    def test_wrong_scope_option(self):
        with self.assertRaises(Exception):validate_answer(example('B01',selected=['B01.industry.manufacturing']))
    def test_hidden_dept_fields(self):
        x=example('A03','COMMON');x['scope_mode']='COMPANY';x['structured_input_values']={'selected_functions':[{'name':'HR'}]}
        with self.assertRaises(ValueError):validate_answer(x)
    def test_department_field(self):
        x=example('A03','COMMON',selected=['A03.mode.department']);x['scope_mode']='DEPARTMENT';x['structured_input_values']={'selected_functions':[{'name':'Finance'}]};self.assertTrue(validate_answer(x))
    def test_invalid_other(self):
        x=example();x['other_text_by_option']={'B11.core_apps.other':'Not selected'}
        with self.assertRaises(ValueError):validate_answer(x)
    def test_typed_schema(self):
        self.assertTrue(validate_answer(example(fields={'apps':[{'name':'NAV','version':None,'hosting':'unknown'}]})))
        with self.assertRaises(Exception):validate_answer(example(fields={'apps':[{'name':'NAV','hosting':'guessed'}]}))
    def test_no_options_on_b29(self):self.assertFalse(Q['B29']['variants']['COMPANY']['choice_groups']);self.assertFalse(Q['B29']['variants']['COMPANY']['thinking_prompts'])
    def test_no_clarification_b29(self):
        x=example('B29');x['clarification_used']=True
        with self.assertRaises(ValueError):validate_answer(x)
    def test_profile_contract(self):
        f={'profile_id':'p1','engagement_id':'e1','snapshot_id':'s1','questionnaire_version':C['version'],'scope_mode':'DEPARTMENT','scope_ids':['procurement'],'respondent_ids':['r1'],'reported_facts':[{'fact_id':'f1','category':'technology','statement':'Manager reports using NAV','source_answer_ids':['a1'],'scope_ids':['procurement'],'status':'respondent_reported'}],'verification_items':[],'conflicts':[],'hypotheses':[],'discovery_plan':{k:[] for k in ['role_groups','areas_to_explore','documents_to_request_with_permission','dependencies','technical_facts_to_verify','exclusions']}}
        Draft202012Validator(P).validate(f)
    def test_docs_match_config(self):
        for n in ['01_Questionnaire_Review_v3.2.md','02_Functional_Specification_v3.2.md']:
            s=(ROOT/n).read_text();self.assertEqual(re.findall(r'^### ([AB]\d\d) — ',s,re.M),C['sequence'])
            for q in Q.values():
                for k,v in q['variants'].items():
                    if k=='DEPARTMENT_MULTI' and n.startswith('01_'):continue
                    self.assertIn(v['wording'],s)
                    for g in v['choice_groups']:
                        for o in g['options']:self.assertIn(o['label'],s)
if __name__=='__main__':unittest.main(verbosity=2)
