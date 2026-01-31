# Different approaches to importing census data via API
# Caitlin Jones-Ngo, MS, PhD



### Using censusapi package ###
library(tidycensus)

# Set API key and load data for a specific variable (e.g., median household income)
census_api_key("your_api_key_here")
acs_data <- get_acs(geography = "tract", variables = "B19013_001", year = 2021)
head(acs_data)




### Using censusapi package ###
library(censusapi)
library(dplyr)

# Set your API key
census_api_key("your_api_key_here")

# Define the variables you want to download
vars <- c("S1501_C01_014E", "S1901_C01_012E", "B25002_003E")  # Example variable codes

# Define geography (e.g., census tracts)
geography <- "tract:*"  # All tracts within the U.S. Add &in=state:06 for California only

# Pull data from the Census API
data <- getCensus(name = "acs/acs5/subject", 
                  vintage = 2019,  # specify the year
                  vars = vars, 
                  region = geography, 
                  key = "your_api_key_here")

# Clean and manipulate the data
data_cleaned <- data %>%
  select(GEOID, NAME, S1501_C01_014E, S1901_C01_012E)  # Select relevant columns

# Save to CSV
write.csv(data_cleaned, "census_data.csv")




### Using jsonlite package ###
library(dplyr)       
library(readr)       
library(purrr)       
library(jsonlite)    # For handling JSON data from the API


### Batch importing census variables
# specify variable names
var <- #specify list of census variables (e.g., S1501_C01_014E, S1901_C01_012E, etc.)
varlabels <- #optional - df with two columns: census var names (e.g., S1501_C01_014E) and labels (e.g., education). Import csv or create df in R.

# importing one variable at a time  
name <- #specify var name or just replace ",name," in the URL
yr <- # specify year
geo <- # specify geography   #zip%20code%20tabulation%20area #county #tract
yourkey <- #specify your API key or just replace ",yourkey,"
  # modify base URL as needed for different survey data, e.g., DEC vs ACS
URL<-paste0("https://api.census.gov/data/",yr,"/acs/acs5/subject?get=NAME,",name,"&for=",geo,":*&in=state:06&key=",yourkey,"") # All tracts within the CA (remove or change &in=state:06)
data <- fromJSON(URL)
data2 <-data %>%
  row_to_names(row_number = 1)
data3 <- data2[,c(2,4,5)] #check what variables you want to keep


# batch import
for (num in 1:24) {  # specify the range of variables in your list of names, e.g., 1:24
  name <- var[num]
  yr <- "2010"      # specify year
  geo <- "tract"    # specify geography   #zip%20code%20tabulation%20area #county #tract
  yourkey <- #specify your API key or just replace ",yourkey,"
  URL<-paste0("https://api.census.gov/data/",yr,"/acs/acs5/subject?get=NAME,",name,"&for=",geo,":*&in=state:06&key=",yourkey,"")
  data <- fromJSON(URL)
  data2 <-data %>%
    row_to_names(row_number = 1)
  data3 <- data2[,c(2,4)]
  write.csv(data3, paste0("R Data/ACS",yr,"_",name,".csv")) # adjust filepath
  rm(name)
  rm(data)
  rm(data2)
  rm(data3)
}

# call data
ACS <- list.files(path = "R Data",                                 # Identify all csv files in folder
                         pattern = "*.csv", full.names = TRUE) %>% 
  lapply(read_csv) %>%                                             # Store all files in list
  purrr::reduce(full_join, by = "zip code tabulation area")        # Full-join data sets into one data set 

### Clean ACS data
# rename columns
varlabel <- ACS_varlabels[with(ACS_varlabels, order(ACS_var)), ]
varname <- varlabel[["Name"]]
oldname <- varlabel[["ACS_var"]]

setnames(ACS, old = oldname, 
         new = varname)