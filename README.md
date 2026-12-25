
<!-- README.md is generated from README.Rmd. Please edit that file -->

# gecko.utils 📊🦎 <img src="man/figures/logo.png" align="right" height="150"/>

**A utility package for streamlined figure saving and metadata
management in R, especially for LaTeX and project-based workflows.**

[![License: GPL
v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](LICENSE.md)
[![R](https://img.shields.io/badge/R-4.4.2-blue.svg)](https://cran.r-project.org/)

## Overview

`gecko.utils` provides utility functions that simplify the process of
saving figures (specifically `ggplot2` plots) while including essential
metadata in file names and captions. This is particularly useful for
LaTeX workflows, archiving older plot versions, and maintaining
consistency across projects. Whether you are working on a manuscript,
report, or project that heavily relies on figures, `gecko.utils` helps
you automate figure saving with script names, dates, and archival
features, so you can focus on your analysis instead of managing files.

## Features

- `theme_gecko()`: A custom `ggplot2` theme with a clean, minimalistic
  design.
- `figure_info()`: Adds metadata (such as the R script name, creation
  date, and R version) directly to plot captions.
- `save_plot_with_metadata()`: Saves `ggplot2` and base R figures with
  structured file names, including the script name and creation date.
  There is an option to automatically archive older versions of figures
  and save the latest version in a subfolder, so that figures can be
  easily referenced from the latest file (without cluttering file names
  with dates).
- `gecko_config()`: Shows and sets project defaults (figure save path,
  default file type, quiet mode), either directly or through an
  interactive menu.
- `show_meta_data()`: Displays metadata for a given data frame,
  including column descriptions, units, and other relevant attributes.
  Before you have to use `meta_data()` to assign metadata to a data
  frame.

## Installation

### Install the development version from GitHub:

``` install
# Install devtools if not already installed
install.packages("devtools")

# Install gecko.utils from GitHub
devtools::install_github("oli208/gecko.utils")
```

------------------------------------------------------------------------

## Usage

### 1. Saving Figures with Metadata:

The function `save_plot_with_metadata()` allows you to save a figure
with a custom file name that includes the script name and creation date.
This improves traceability and ensures you can quickly identify figures
based on their origin. Supported file types are `png`, `pdf`, `jpeg`,
`tiff` and `svg` (`svg` requires the `svglite` package).

``` r
library(gecko.utils)
library(ggplot2)

# Example plot
p <- ggplot(iris, aes(x = Sepal.Length, y = Sepal.Width, colour = Species)) +
  geom_point() +
  labs(
    title = "Sepal dimensions of iris flowers",
    x = "Sepal Length (cm)",
    y = "Sepal Width (cm)",
    colour = "Species"
  ) 
```

``` save
# Save plot using save_plot_with_metadata
save_plot_with_metadata(plot_name = "scatterplot", plot = p, save_dir = "images", width = 10, height = 7)
```

There are several arguments you can use with `save_plot_with_metadata()`
to customize the file name. With the example above, the saved figure
will be named `scriptname_scatterplot_210920.png` and saved in the
`images/` directory. The aim is to make it easier to identify the script
that generated the figure and when it was created. If you set a default
save path with `gecko_config()` (see below), you can leave out
`save_dir`.

The `preserve_latest` argument is particularly useful when you want to
save the latest version of a figure, want to keep different version of a
plot and you use LaTex or other tools that require a specific file name.
In this case, the function saves the newest figure without a date in the
filename. The first export of a day moves the previous version to an
archive folder (one backup per day, i.e. the state before that day’s
work). Further exports on the same day only overwrite the latest file.
To keep more versions per day, add a time to `timestamp_format`,
e.g. `"%y%m%d_%H%M%S"`.

``` r
# Save plot using save_plot_with_metadata
save_plot_with_metadata(plot_name = "scatterplot", plot = p, save_dir = "images", preserve_latest = TRUE, width = 10, height = 7)
```

The file structure will look like this:

    /graphics/
      ├── latest/
      │   └── myscript_plot1.png
      │   └── myscript_plot2.png
      │   └── myscript_plot3.png
      ├── archive/
      │   └── myscript_plot1_240828.png
      │   └── myscript_plot1_240914.png
      │   └── myscript_plot1_240916.png
      │   └── myscript_plot2_241028.png

Older versions of the plot are moved to the `archive/` folder, while the
most recent version is saved in `latest/` and can be referenced in your
document without the date in the filename. The filenames itself help you
to identify the script that generated the figure.

### 2. Customizing `ggplot2` Figures with `theme_gecko()`

This package also includes a custom `ggplot2` theme called
`theme_gecko()`. This theme improves the typography and styling of your
plots. The main goal is to make your plots more clear without
distracting elements. You can use it with any `ggplot2` plot by adding
`+ theme_gecko()` to your plot code.

``` r
# Apply the gecko theme to the plot
p + 
  theme_gecko()
```

### 3. Add Figure Metadata with `figure_info()`

Enhance `ggplot` figures by embedding important metadata like script
name, creation date, and R version directly into the plot caption. The
caption will be displayed at the bottom of the plot and will include the
script name, creation date, and R version used to generate the plot.

``` r
# Add figure info (script name, date, R version) to the plot caption
p + 
  figure_info()
```

<img src="man/figures/README-figure_info_theme_gecko-1.png" alt="" width="80%" style="display: block; margin: auto;" />

### 4. Set Project Defaults with `gecko_config()`

`gecko_config()` shows and sets the defaults of the package: the folder
for your figures (`savepath`), the default file type (`filetype`) and
whether the package prints informational messages (`quiet`). This is
useful when you work in R projects (RStudio project, R package or git
repository) and want to save figures in a specific folder without
repeating the path in every call.

Called without arguments in an interactive session, it shows the current
settings and a menu to change them. Every change takes effect
immediately. You can also set everything directly:

``` r
# Show the settings and change them interactively
gecko_config()

# Set the values directly
gecko_config(savepath = "images", filetype = "pdf")

# Go back to the defaults
gecko_config(reset = TRUE)
```

A relative `savepath` is always resolved from the project root, no
matter which working directory your script runs in. The settings are
applied immediately and stored in a block of the project’s `.Rprofile`,
so they are available again in the next session. Use
`save_to_project = FALSE` to change them for the current session only.
If you attach the package, it prints the active settings. Use
`suppressPackageStartupMessages()` or `gecko_config(quiet = TRUE)` to
silence this and other informational messages.

## Metadata viewer

The Metadata Viewer provides an approach to managing metadata in data
frames. It allows users to dynamically display metadata such as
descriptions, units and additional information. Metadata is stored
directly as attributes of each column, ensuring accessibility and
avoiding clutter with multiple data frames.

### Add Metadata to Dataframe

To start, we need to create a metadata dataframe containing information
about each column in the `airquality` dataset.

### Create Metadata DataFrame

Before assigning metadata to a dataset, it is necessary to create or
load a metadata table. This metadata should contain relevant annotations
such as descriptions and units for each variable. The following example
demonstrates how to create a metadata table for the built-in airquality
dataset.

``` r
# Load the airquality dataset
data(airquality)

head(airquality)
#>   Ozone Solar.R Wind Temp Month Day
#> 1    41     190  7.4   67     5   1
#> 2    36     118  8.0   72     5   2
#> 3    12     149 12.6   74     5   3
#> 4    18     313 11.5   62     5   4
#> 5    NA      NA 14.3   56     5   5
#> 6    28      NA 14.9   66     5   6
```

``` r
# Create metadata dataframe
metadata_airquality <- data.frame(
  Datafield = names(airquality),
  Description = c(
    "Mean Ozone concentration from 1300 to 1500 hours at Roosevelt Island",
    "Solar radiation in the frequency band 4000–7700 Angstroms from 0800 to 1200 hours at Central Park",
    "Average wind speed at 0700 and 1000 hours at LaGuardia Airport",
    "Maximum daily temperature at LaGuardia Airport",
    "Month of measurement",
    "Day of the month"
  ),
  Unit = c("ppb", "Langley", "mph", "F", "-", "-")
)
```

The metadata table consists of three columns:

- **Datafield:** The variable name in the dataset.
- **Description:** A textual description of what the variable
  represents.
- **Unit:** The measurement unit associated with the variable (if
  applicable).

| Datafield | Description | Unit |
|:---|:---|:---|
| Ozone | Mean Ozone concentration from 1300 to 1500 hours at Roosevelt Island | ppb |
| Solar.R | Solar radiation in the frequency band 4000–7700 Angstroms from 0800 to 1200 hours at Central Park | Langley |
| Wind | Average wind speed at 0700 and 1000 hours at LaGuardia Airport | mph |
| Temp | Maximum daily temperature at LaGuardia Airport | F |
| Month | Month of measurement | \- |
| Day | Day of the month | \- |

### Assign Metadata to the Data Frame

To link the metadata to the airquality dataset, the metadata table is
assigned using the `meta_data()` function. This function stores metadata
attributes directly within the data frame columns.

``` r
# combinde the metadata with the data frame
meta_data(airquality) <- metadata_airquality
```

### Add Metadata for New Column

In progress

### Show Metadata of Dataframe

The metadata can be displayed in the console or in the Viewer tab of
RStudio.

``` r
# Show metadata in the console
show_meta_data(airquality)
#>    Column   Class
#> 1   Ozone integer
#> 2 Solar.R integer
#> 3    Wind numeric
#> 4    Temp integer
#> 5   Month integer
#> 6     Day integer
#>                                                                                         Description
#> 1                              Mean Ozone concentration from 1300 to 1500 hours at Roosevelt Island
#> 2 Solar radiation in the frequency band 4000–7700 Angstroms from 0800 to 1200 hours at Central Park
#> 3                                    Average wind speed at 0700 and 1000 hours at LaGuardia Airport
#> 4                                                    Maximum daily temperature at LaGuardia Airport
#> 5                                                                              Month of measurement
#> 6                                                                                  Day of the month
#>      Unit
#> 1     ppb
#> 2 Langley
#> 3     mph
#> 4       F
#> 5       -
#> 6       -
```

For better readability, metadata can also be displayed in RStudio’s
Viewer tab as an interactive table. To display the metadata in the
Viewer tab in RStudio, use the `show_in_viewer` argument.

``` r
# Show metadata in the Viewer tab
show_meta_data(airquality, show_in_viewer = TRUE)
```

![](man/figures/metadata_viewer.png)

You can also filter the displayed metadata to only show specific fields,
such as `Description`.

``` r
# Show only Description in the Viewer tab
show_meta_data(airquality, fields = c("Description"), show_in_viewer = TRUE)
```

------------------------------------------------------------------------

## Contributing

Contributions are welcome! If you would like to contribute:

1.  Fork the repository.
2.  Create a new branch (`git checkout -b feature-branch`).
3.  Make your changes.
4.  Push your branch (`git push origin feature-branch`).
5.  Create a pull request.

## Feedback

If you encounter any bugs or have suggestions for new features, please
feel free to open an issue on the [GitHub issues
page](https://github.com/oli208/gecko.utils/issues).

------------------------------------------------------------------------

Happy plotting with **`gecko.utils`**! 🦎

------------------------------------------------------------------------
