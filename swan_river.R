library(leaflet)
library(tidyverse)
library(sf)
library(htmlwidgets)
library(glue)

shipwrecks <- read_csv("Swan Shipwrecks.csv") %>% st_as_sf(coords = c("Lon", "Lat"))

popup = glue('<b>{shipwrecks$Name}</b></br>
             Sunk: {shipwrecks$Sunk}</br>
             {shipwrecks$Description}</br>
             <a href="{shipwrecks$Link}" target="_blank">More info 🔗</a>')


map <- leaflet(shipwrecks, options = leafletOptions(preferCanvas = TRUE)) %>% 
  addTiles(
                   urlTemplate = "https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png?key=cb1_2myl_1_31461085fa422f814744aaaf",
                   attribution = '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors &copy; <a href="https://carto.com/attributions">CARTO</a>',
                   options = tileOptions(minZoom = 8, maxZoom = 17),
                   group="basemap") %>% 
  groupOptions("basemap", zoomLevels = 0:18) %>% 
  addCircleMarkers(popup = popup,
             color = "#1B54A8", radius=5, opacity=0.7, weight = 6,
             popupOptions = popupOptions(maxHeight = 320)) %>% 
  addScaleBar(position = 'bottomleft') %>% 
  htmlwidgets::onRender(paste0("
    function(el, x) {
      $('head').append('<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no\" />');
    }"))
map
saveWidget(map, file="index.html", title="Shipwrecks of the Swan River")
