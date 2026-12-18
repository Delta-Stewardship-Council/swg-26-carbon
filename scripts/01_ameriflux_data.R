###################################################
### Script for reading Hydrofocus maps from Box ###
###################################################

### ==========================================
### 1) Setup & Package Management
### ==========================================
source("tools/-setup.r")           # Establishes shared folder structures
source("tools/box_authentication.R") # Authenticates Box connection

# Function to safely install missing packages without re-installing existing ones
required_packages <- c("boxr", "sf", "terra", "readr", "dplyr", "tidyr", 
                       "here", "vctrs", "ggplot2", "leaflet", "ggspatial", "prettymapr")

missing_packages <- required_packages[!(required_packages %in% installed.packages()[, "Package"])]
if(length(missing_packages) > 0) {
    install.packages(missing_packages)
}

# Load libraries
library(boxr)
library(sf)
library(terra)
library(readr)
library(dplyr)
library(tidyr)
library(here)
library(ggplot2)
library(ggspatial)

# install amerifluxr. because it was removed from CRAN in Dec 2025, you can install 
# an archived version like this:
# Download archived package
# download.file(
#   url = "https://cran.r-project.org/src/contrib/Archive/amerifluxr/amerifluxr_1.0.0.tar.gz",
#   destfile = "amerifluxr_1.0.0.tar.gz",
#   mode = "wb"
# )

# install dependencies
# install.packages(
#   c("heatmaply", "RCurl"),
#   repos = "https://cloud.r-project.org"
# )

# Install package
# install.packages(
#   "amerifluxr_1.0.0.tar.gz",
#   repos = NULL,
#   type = "source"
# )

# Load package
 library(amerifluxr)

# vignettes are not rendered by default, to include additional documentation, use:
# if(!require(devtools)){install.packages("devtools")}
# devtools::install_github("chuhousen/amerifluxr", build_vignettes = TRUE)
# library("amerifluxr")


### ==========================================
### 2) Ameriflux site selection
### ==========================================

# obtain a list of ameriflux sites
site <- amf_site_info()

# the following downloads AmeriFlux flux/met data from multiple sites. The downloaded files
# are organized by sites, with one zipped filed per site

# define which sites in the Delta
delta_sites <- c("US-Bi1","US-Bi2","US-Dmg","US-DS1","US-DS2","US-DS3","US-Hsm","US-Myb",
"US-Snd","US-Sne","US-Snf","US-Si1","US-Si2","US-Srr","US-Tw1","US-Tw2","US-Tw3","US-Tw4",
"US-Tw5","US-Tw6","US-Twt","US-Wb1")
# there doesn't appear to be data online for Si1, Si2, Wb1, and Tw6.

# download predefined Delta sites
amf_download_base(user_id = "eastmanb13", # use your ameriflux username
                  user_email = "brooke.eastman@deltacouncil.ca.gov", # use your ameriflux account email
                  site_id = delta_sites,
                  data_product = "BASE-BADM", # currently does not support download of Ameriflux gap-filled product
                  data_policy = "CCBY4.0",
                  agree_policy = TRUE,
                  intended_use = "synthesis",
                  intended_use_text = "Sacramento-San Joaquin Delta carbon and subsidence reversal data synthesis",
                  verbose = TRUE,
                  out_dir = tempdir())




