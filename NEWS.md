# gecko.utils (development version)

* New `gecko_config()` to show and set the default save path, file type and the quiet mode. Settings can be given directly or chosen interactively and are stored in a managed block in the project's `.Rprofile`. The options are named `gecko.utils.savepath`, `gecko.utils.filetype` and `gecko.utils.quiet`.
* `save_plot_with_metadata()`: supported file types are now `png`, `pdf`, `jpeg`, `tiff` and `svg`. `eps`, `ps`, `tex`, `wmf` and `bmp` were removed. `svg` needs the svglite package and gives an installation hint if it is missing. With `use_device = TRUE`, `jpeg` and `tiff` can be copied from the active device as well.
* Informational messages of the package (saving, archiving, script name hint) go through one helper and can be silenced with `gecko_config(quiet = TRUE)` or `options(gecko.utils.quiet = TRUE)`. `save_plot_with_metadata()` reports the saved path.
* `save_plot_with_metadata()` reads its defaults from `gecko.utils.savepath` and `gecko.utils.filetype`.
* `save_plot_with_metadata()`: with `preserve_latest = TRUE` the export is written to a temporary file first; the previous version is archived and replaced only after the export succeeded. Documented the one-backup-per-day behavior.
* `get_current_script_path()` now checks Quarto (`QUARTO_DOCUMENT_FILE`), knitr, `source()`/`Rscript` and finally the active RStudio editor tab. Empty results no longer produce filenames with a leading underscore; a hint is shown once per session. The deprecated `rprojroot::thisfile()` is no longer used.
* `save_plot_with_metadata()`: the default size (8 x 6 inches) is now converted when only `units` is changed, so the physical size stays the same instead of becoming 8 x 6 cm.
