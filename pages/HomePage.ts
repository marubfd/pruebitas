import { Page } from '@playwright/test';

export class HomePage {
  readonly page: Page;

  constructor(page: Page) {
    this.page = page;
  }

  async goto() {
    await this.page.goto('https://www.BlazeDemo.com/');
  }

  async searchFlight(fromPort: string, toPort: string) {
    await this.page.locator('select[name="fromPort"]').selectOption(fromPort);
    await this.page.locator('select[name="toPort"]').selectOption(toPort);
    await this.page.getByRole('button', { name: 'Find Flights' }).click();
    console.log(`🔍 Buscando vuelos: ${fromPort} → ${toPort}`);
  }
}
