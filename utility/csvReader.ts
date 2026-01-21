import fs from 'fs';
import path from 'path';
import { parse } from 'csv-parse/sync';

export function readCSV<T>(csvFileName: string): T[] {
  const csvFilePath = path.join(__dirname, csvFileName);
  const csvData = fs.readFileSync(csvFilePath, 'utf-8');
  const records = parse(csvData, {
    columns: true,
    skip_empty_lines: true
  });
  
  return records as T[];
}
