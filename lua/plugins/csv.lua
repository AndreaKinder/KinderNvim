-- Soporte para archivos CSV: resaltado por columnas, navegación y borrado
-- que respeta las comas. Ver :CSVTable, :CSVHeader, :CSVWhatColumn, etc.
return {
  "hatton/csv.vim",
  ft = { "csv", "tsv" },
  init = function()
    -- No desactivar el resaltado de sintaxis al abrir un CSV
    vim.g.csv_default_delimiter = ","
  end,
}
