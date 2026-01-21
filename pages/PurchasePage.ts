import { Page } from '@playwright/test';

interface PurchaseData {
  name: string;
  address: string;
  city: string;
  state: string;
  zipCode: string;
  cardType: string;
  cardNumber: string;
  month: string;
  year: string;
  nameOnCard: string;
}

export class PurchasePage {
  readonly page: Page;

  constructor(page: Page) {
    this.page = page;
  }

  async fillPurchaseForm(data: PurchaseData) {
    await this.page.getByRole('textbox', { name: 'Name', exact: true }).fill(data.name);
    await this.page.getByRole('textbox', { name: 'Address' }).fill(data.address);
    await this.page.getByRole('textbox', { name: 'City' }).fill(data.city);
    await this.page.getByRole('textbox', { name: 'State' }).fill(data.state);
    await this.page.getByRole('textbox', { name: 'Zip Code' }).fill(data.zipCode);
    await this.page.locator('#cardType').selectOption(data.cardType);
    await this.page.getByRole('textbox', { name: 'Credit Card Number' }).fill(data.cardNumber);
    await this.page.getByRole('textbox', { name: 'Month' }).fill(data.month);
    await this.page.getByRole('textbox', { name: 'Year' }).fill(data.year);
    await this.page.getByRole('textbox', { name: 'Name on Card' }).fill(data.nameOnCard);
  }

  async completePurchase() {
    await this.page.getByRole('button', { name: 'Purchase Flight' }).click();
  }
}
