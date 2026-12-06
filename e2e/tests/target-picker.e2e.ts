import { test } from '@e2e-dev/mobile';
import { expect } from 'e2e';

// example アプリの該当箇所ピッカー（FeedpulseTargetPicker）を検証する。
// 「送信」ボタンは Feedpulse のサーバーへ接続するため扱わない。

test('起動直後は未選択で、操作できるボタンが表示される', async ({ app, screen }) => {
  await app.open();

  await expect(screen.getByText('（未選択）')).toBeVisible();
  await expect(screen.getByRole('button', '該当箇所を選ぶ')).toBeVisible();
  await expect(screen.getByRole('button', 'キャンセル')).toBeVisible();
  await expect(screen.getByRole('button', '送信')).toBeVisible();
});

test('ボタンを選ぶと、その FeedpulseTarget の id が結果に出る', async ({ app, screen }) => {
  await app.open();

  await screen.getByRole('button', '該当箇所を選ぶ').tap();
  await screen.getByRole('button', '購入する').tap();

  await expect(screen.getByText(/checkout_button/)).toBeVisible();
});

test('入力欄を選ぶと、その FeedpulseTarget の id が結果に出る', async ({ app, screen }) => {
  await app.open();

  await screen.getByRole('button', '該当箇所を選ぶ').tap();
  await screen.getByRole('textbox', 'Email').tap();

  await expect(screen.getByText(/email_field/)).toBeVisible();
});

test('選択中にキャンセルすると、結果がキャンセルになる', async ({ app, screen }) => {
  await app.open();

  await screen.getByRole('button', '該当箇所を選ぶ').tap();
  await screen.getByRole('button', 'キャンセル').tap();

  await expect(screen.getByText('（未選択）')).not.toBeVisible();
});
