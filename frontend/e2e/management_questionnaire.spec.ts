import { test, expect, type Page } from '@playwright/test';

// Management Discovery v3.2, Part A, in the browser: the leadership page shows
// the questionnaire for an engagement switched to it; A01–A03 come from the
// configuration; Back, Save & pause and Resume keep answers; a department-level
// scope needs an actual department name and a confirmation; once confirmed the
// server moves to B01 (Part B screens are not built yet).
//
// Setup: `docker compose up`, then
//   docker compose exec rails bundle exec rails e2e:seed_management_questionnaire
// The tests run in order over one seeded key user — seed again before re-running.

const EMAIL = process.env.E2E_MQ_EMAIL ?? 'mq-e2e@mjadi.test';
const PASSWORD = process.env.E2E_MQ_PASSWORD ?? 'QuestionnaireE2E123!';

test.describe.configure({ mode: 'serial' });

async function login(page: Page) {
  await page.goto('/company/login');
  await page.getByRole('textbox', { name: 'Email' }).fill(EMAIL);
  await page.getByRole('textbox', { name: 'Password' }).fill(PASSWORD);
  await page.getByRole('button', { name: 'Sign in' }).click();
  await expect(page).toHaveURL(/\/company\/dashboard/);
  await page.goto('/company/leadership');
}

const answerBox = (page: Page) => page.getByRole('textbox', { name: 'Your answer' });
const progress = (page: Page) => page.getByTestId('mq-progress');

test.describe('the management questionnaire, Part A', () => {
  test('starts from the configuration and saves A01 with text, a role and details', async ({ page }) => {
    await login(page);
    await expect(page.getByRole('heading', { name: 'Management discovery', level: 1 })).toBeVisible();
    await expect(page.getByText('Your conversation with Mjadi')).toHaveCount(0);
    // v3.2 naming in the sidebar and the browser tab; KeyPerson keeps "Leadership conversation".
    await expect(page.getByRole('link', { name: /Management discovery/ })).toBeVisible();
    await expect(page).toHaveTitle(/Management discovery/);
    await page.getByRole('button', { name: 'Start' }).click();

    await expect(progress(page)).toHaveText('Question 1 of 3');
    await expect(
      page.getByText('Could you tell us your name, your position and which parts of the organization you are responsible for?')
    ).toBeVisible();
    await expect(page.getByRole('checkbox', { name: 'CEO/managing director' })).not.toBeChecked();

    await answerBox(page).fill('Omar Nasser, CEO. I look after the whole business.');
    await page.getByRole('checkbox', { name: 'CEO/managing director' }).check();
    await page.getByRole('textbox', { name: 'Job title' }).fill('Chief Executive');
    await page.getByRole('button', { name: 'Save & next' }).click();
    await expect(progress(page)).toHaveText('Question 2 of 3');
  });

  test('pauses, resumes after a reload, and goes Back to the saved answer', async ({ page }) => {
    await login(page);
    await expect(progress(page)).toHaveText('Question 2 of 3');
    await expect(page.getByText('What is the name of your organization, and where is it based?')).toBeVisible();
    await page.getByRole('textbox', { name: 'Organization name' }).fill('Questionnaire E2E Co');
    await page.getByRole('combobox', { name: 'Headquarters country' }).fill('United Arab Emirates');
    await page.getByRole('button', { name: 'Save & pause' }).click();
    await expect(page.getByText('Saved and paused')).toBeVisible();

    await page.reload();
    await expect(page.getByText('Saved and paused')).toBeVisible();
    await page.getByRole('button', { name: 'Resume' }).click();
    await expect(progress(page)).toHaveText('Question 2 of 3');
    await expect(page.getByRole('textbox', { name: 'Organization name' })).toHaveValue('Questionnaire E2E Co');

    await page.getByRole('button', { name: 'Back' }).click();
    await expect(progress(page)).toHaveText('Question 1 of 3');
    await expect(answerBox(page)).toHaveValue('Omar Nasser, CEO. I look after the whole business.');
    await expect(page.getByRole('checkbox', { name: 'CEO/managing director' })).toBeChecked();
    await page.getByRole('button', { name: 'Save & next' }).click();

    await expect(page.getByRole('textbox', { name: 'Organization name' })).toHaveValue('Questionnaire E2E Co');
    await page.getByRole('button', { name: 'Save & next' }).click();
    await expect(progress(page)).toHaveText('Question 3 of 3');
  });

  test('needs a department name and a confirmation, then enters Part B with that department', async ({ page }) => {
    await login(page);
    await expect(page.getByText(/company-wide assessment or a department-level assessment/)).toBeVisible();
    await expect(page.getByRole('button', { name: 'Not sure / discuss with Mjadi' })).toBeVisible();
    // No department controls until department-level is chosen.
    await expect(page.getByRole('textbox', { name: 'Actual department name' })).toHaveCount(0);

    // Exactly two scope cards, nothing preselected.
    await expect(page.getByRole('radio')).toHaveCount(2);
    await expect(page.getByRole('radio', { name: 'Company-wide' })).not.toBeChecked();
    await page.getByRole('radio', { name: 'Department-level' }).check();
    // Optional row details stay folded until asked for.
    await expect(page.getByRole('textbox', { name: 'Parent unit (if relevant)' })).toBeHidden();
    await expect(page.getByText('Which department or business function would you like us to assess?')).toBeVisible();
    await expect(page.getByRole('button', { name: 'Save & next' })).toBeEnabled();

    // A suggestion only fills an editable name.
    await page.getByRole('checkbox', { name: 'Procurement' }).check();
    const name = page.getByRole('textbox', { name: 'Actual department name' });
    await expect(name).toHaveValue('Procurement');
    await name.fill('Procurement & Supply');
    await expect(page.getByRole('button', { name: 'Save & next' })).toBeDisabled();
    await page.getByRole('checkbox', { name: /I confirm the scope/ }).check();
    await expect(page.getByText('Department-level assessment: Procurement & Supply')).toBeVisible();
    await page.getByRole('button', { name: 'Save & next' }).click();

    await expect(page.getByText('Part A is complete')).toBeVisible();
    await expect(page.getByTestId('mq-confirmed-scope')).toHaveText('Assessment scope: Department-level: Procurement & Supply');
    await expect(page.getByText(/focus on the department, its responsibilities/)).toBeVisible();
  });

  test('changing the scope after Part B started asks for confirmation first', async ({ page }) => {
    await login(page);
    // Back from Part B to A03, then the server's own state after re-answering.
    await page.getByRole('button', { name: 'Back to the scope' }).click();
    await expect(progress(page)).toHaveText('Question 3 of 3');
    await expect(page.getByRole('textbox', { name: 'Actual department name' })).toHaveValue('Procurement & Supply');

    await page.getByRole('button', { name: 'Not sure / discuss with Mjadi' }).click();
    await expect(page.getByRole('heading', { name: 'Change the assessment scope?' })).toBeVisible();
    await page.getByRole('button', { name: 'Cancel' }).click();
    await expect(progress(page)).toHaveText('Question 3 of 3');
  });
});
