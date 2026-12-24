import { expect, test } from '@playwright/test';

test('a nova aplicação abre a página inicial em português', async ({
  page,
}) => {
  await page.goto('/');

  await expect(
    page.getByRole('heading', {
      name: 'A fundação técnica está pronta para evoluir.',
    }),
  ).toBeVisible();
  await expect(page.locator('html')).toHaveAttribute('lang', 'pt-BR');
});

test('a preferência de tema manual persiste após recarregar', async ({
  page,
}) => {
  await page.emulateMedia({ colorScheme: 'light' });
  await page.goto('/');

  const root = page.locator('html');
  await expect(root).not.toHaveClass(/dark/);
  await page.getByRole('button', { name: 'Alternar tema' }).click();
  await expect(root).toHaveClass(/dark/);

  await page.reload();
  await expect(root).toHaveClass(/dark/);
});
