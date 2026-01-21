import { Page } from '@playwright/test';

export class FlightsPage {
  readonly page: Page;

  constructor(page: Page) {
    this.page = page;
  }

  async selectCheapestFlight(): Promise<{ airline: string; price: string }> {
    // Esperar a que cargue la tabla de vuelos
    await this.page.waitForSelector('table tbody tr');
    
    // Obtener todas las filas de vuelos
    const rows = await this.page.locator('table tbody tr').all();
    
    console.log(`📋 Vuelos encontrados: ${rows.length}`);
    
    // Encontrar el vuelo con el precio más barato
    let minPrice = Infinity;
    let cheapestRowIndex = 0;
    
    for (let i = 0; i < rows.length; i++) {
      // Obtener todas las celdas de la fila
      const cells = await rows[i].locator('td').all();
      
      // El precio debería estar en una celda que contiene "$"
      let priceValue = Infinity;
      for (const cell of cells) {
        const text = await cell.textContent();
        if (text?.includes('$')) {
          priceValue = parseFloat(text.replace('$', '').trim());
          break;
        }
      }
      
      console.log(`  Vuelo ${i + 1}: $${priceValue}`);
      
      if (priceValue < minPrice) {
        minPrice = priceValue;
        cheapestRowIndex = i;
      }
    }
    
    // Capturar aerolínea y precio de la fila más barata
    const cheapestRow = rows[cheapestRowIndex];
    const cells = await cheapestRow.locator('td').all();
    
    let selectedAirline = '';
    let selectedPrice = '';
    
    // Recorrer las celdas para encontrar aerolínea y precio
    for (let i = 0; i < cells.length; i++) {
      const text = await cells[i].textContent();
      
      // Si contiene $ es el precio
      if (text?.includes('$')) {
        selectedPrice = text.trim();
      }
      
      // La aerolínea está después del número de vuelo (que es un número de 4 dígitos)
      // Buscamos la celda que tiene texto pero no es número, fecha, hora, ni precio
      if (text && !text.includes('$') && !text.includes(':') && !text.includes('Choose') && !/^\d+$/.test(text.trim())) {
        // Si no hemos encontrado aerolínea todavía y el texto no parece ser una ciudad
        if (!selectedAirline && text.length > 2) {
          selectedAirline = text.trim();
        }
      }
    }
    
    console.log(`✅ Vuelo más barato seleccionado: ${selectedAirline} - ${selectedPrice} (Fila ${cheapestRowIndex + 1})`);
    
    // Hacer click en el botón "Choose This Flight" del vuelo más barato
    await cheapestRow.getByRole('button', { name: 'Choose This Flight' }).click();
    
    return {
      airline: selectedAirline?.trim() || '',
      price: selectedPrice?.trim() || ''
    };
  }
}
