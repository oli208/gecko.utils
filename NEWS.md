# gecko.utils (development version)

* `save_plot_with_metadata()`: with `preserve_latest = TRUE` the export is written to a temporary file first; the previous version is archived and replaced only after the export succeeded. Documented the one-backup-per-day behavior.
* `get_current_script_path()` now checks Quarto (`QUARTO_DOCUMENT_FILE`), knitr, `source()`/`Rscript` and finally the active RStudio editor tab. Empty results no longer produce filenames with a leading underscore; a hint is shown once per session. The deprecated `rprojroot::thisfile()` is no longer used.
* `save_plot_with_metadata()`: the default size (8 x 6 inches) is now converted when only `units` is changed, so the physical size stays the same instead of becoming 8 x 6 cm.
