import { test, expect } from '@playwright/test';
import path from 'path';
import * as XLSX from 'xlsx';
import { HomePage } from '../pages/HomePage';
import { FlightsPage } from '../pages/FlightsPage';
import { PurchasePage } from '../pages/PurchasePage';
import { readCSV } from '../utility/csvReader';

// Definir el tipo de datos que tiene cada fila del CSV
interface TestData {
  fromPort: string;
  toPort: string;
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

// Definir el tipo de datos para el reporte Excel
interface ReportData {
  'Test N': number;
  'Nombre': string;
  'Origen': string;
  'Destino': string;
  'Aerolínea': string;
  'Precio': string;
}

// Array para acumular los datos del reporte
const reportData: ReportData[] = [];

// Leer y parsear el archivo CSV
const records = readCSV<TestData>('testData.csv');

// Ejecutar los tests de forma secuencial (uno tras otro)
test.describe.serial('Compras de vuelos desde CSV', () => {
  let testNumber = 0;
  
  for (const record of records) {
    test(`Compra de vuelo - ${record.name}`, async ({ page }) => {
      testNumber++;
      
      // Instanciar las páginas
      const homePage = new HomePage(page);
      const flightsPage = new FlightsPage(page);
      const purchasePage = new PurchasePage(page);
      
      // Navegar y buscar vuelos
      await homePage.goto();
      await homePage.searchFlight(record.fromPort, record.toPort);
      
      // Seleccionar el vuelo más barato
      const flightInfo = await flightsPage.selectCheapestFlight();
      
      // Completar el formulario de compra
      await purchasePage.fillPurchaseForm(record);
      await purchasePage.completePurchase();
      
      // Agregar datos al reporte
      reportData.push({
        'Test N': testNumber,
        'Nombre': record.name,
        'Origen': record.fromPort,
        'Destino': record.toPort,
        'Aerolínea': flightInfo.airline,
        'Precio': flightInfo.price
      });
      
      console.log(`✓ Test ${testNumber} completado - ${record.name}`);
      
      await page.close();
    });
  }
  
  // Generar el archivo Excel después de que terminen TODOS los tests
  test.afterAll(() => {
    const worksheet = XLSX.utils.json_to_sheet(reportData);
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, worksheet, 'Resultados Tests');
    
    // Generar nombre con timestamp para evitar conflictos
    const timestamp = new Date().toISOString().replace(/:/g, '-').replace(/\..+/, '');
    const excelPath = path.join(__dirname, '..', 'test-results', `ReporteVuelos_${timestamp}.xlsx`);
    XLSX.writeFile(workbook, excelPath);
    
    console.log(`\n📊 Reporte Excel generado con ${reportData.length} registros en: ${excelPath}`);
  });
});