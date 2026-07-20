# install packages
# (database/R resource; dbplyr documentation; DTSC-560 class notes)

install.packages("tidyverse")
install.packages("cluster")
install.packages("fpc")
install.packages("DBI")
install.packages("dbplyr")
install.packages("RPostgreSQL")


# load libraries
# (database/R resource; dbplyr documentation; DTSC-560 class notes)

library(tidyverse)
library(cluster)
library(fpc)
library(DBI)
library(dbplyr)
library(RPostgreSQL)


# set working directory
# (DTSC-560 class notes)

setwd("C:/CAPSTONE1")


# connect to PostgreSQL database
# (database/R resource; dbplyr documentation)

con <- dbConnect(
  RPostgreSQL::PostgreSQL(),
  dbname = "TV_DB_1",
  host = "localhost",
  port = 5432,
  user = "postgres",
  password = "Lun@R33d525!")


# pull item_usage view from the database
# (dbplyr documentation)

item_usage <- tbl(con, "item_usage_stats") |>
  collect()

View(item_usage)


# create a dataframe with only the continuous numeric variables for clustering
# (DTSC-560 class notes)

itemsdf <- item_usage[c(-1, -2)]

View(itemsdf)


# normalize each variable using z-scores
# (DTSC-560 class notes)

itemsdfn <- scale(itemsdf)

View(itemsdfn)


# set random number seed to replicate the analysis
# (DTSC-560 class notes)

set.seed(42)


# create function to calculate total within-cluster sum of squared deviations
#to use in elbow plot
# (DTSC-560 class notes)

wss <- function(k) {kmeans(itemsdfn, k, nstart = 10) $tot.withinss}


# create range of k values for elbow plot
# (DTSC-560 class notes)

k_values <- 1:10


# run the function to create the range of values for the elbow plot
# (DTSC-560 class notes)

wss_values <- map_dbl(k_values, wss)


# create a dataframe containing both k_values and wss_values
# (DTSC-560 class notes)

elbowdf <- data.frame(k_values, wss_values)


# graph the elbow plot
# (DTSC-560 class notes)

ggplot(elbowdf, mapping = aes(x = k_values, y = wss_values)) +
  geom_line() + geom_point()
#the kink is at about 4; however I am still going to go with 3 clusters 


# running k-means clustering with 3 clusters
# (DTSC-560 class notes)

k3 <- kmeans(itemsdfn, 3, nstart = 1000)


# display the structure of the 3-means clustering object
# (DTSC-560 class notes)

str(k3)
# the values have been grouped in 3 clusters with sizes 510, 341 , 53
# third cluster has the smallest sum of squared distances from their center
# since withinss is 62.3 (significantly lower then 1st and 2nd cluster)
# betweenss is 1042 which shows a greater separation between clusters
# 3rd cluster is further isolated with a higher concentration which is good

# display information on 3-means clustering
# (DTSC-560 class notes)

k3
# almost 60% of variation is explained by the clustering which is good


# display cluster statistics using euclidean distance
# (DTSC-560 class notes)

cluster.stats(dist(itemsdfn, method="euclidean"), k3$cluster)
#2nd cluster is most dense (looking at avg.distance)
# silhouette width is about 0.43 showing decent separation levels
# cluster 3 has strongest avg silwidth (strongest separation)


# create a new dataframe to bind each row to the cluster its associated with
# so we can examine more characteristics of each cluster
# (DTSC-560 class notes)

usage_clusters <- cbind(item_usage, clusterID = k3$cluster)
# added a cluster_id column and use the cbind function to bind the column

View(usage_clusters)


# write data frame to csv file to analyze in Excel
# (DTSC-560 class notes)

write.csv(usage_clusters, "item_usage_kmeans.csv")


# calculate variable averages for all non-normalized observations for comparison
# (DTSC-560 class notes)

summarize_all(itemsdf, mean)
# avg_qty = 2.00 (on average, 2 units per month) so with no clustering, 
# the average of ALL items sold is 2 per month
# before clustering, actual item demand varied about 0.88 units from that

# calculate variable averages for each cluster
# using the pipe ( |> ) tool for combing functions
# (DTSC-560 class notes)

usage_clusters |>
  group_by(clusterID) |>
  summarize(
    avg_qty = mean(avg_qty),
    std_dev_qty = mean(std_dev_qty))
# cluster 2 is the lowest priority and will not be included in cycle counts
# cluster 1 is too inconsistent (high stdv) and demand is average (2.20)
# cluster 3 is significantly above the average at 3.24
# cluster 3 has low variability with 0.187 std_dev

# now I can open the csv file and filter cluster_id to 3 for each store
# and generate a separate list for each store's cycle counts
# this ensures that high-demand items are always accounted for and on hand
# Business decision: Increase order frequency for cluster 3 items and
# decrease order frequency for cluster 2 items.
# the decision to only count items that matter most at a given time will save
# significant labor time compared to counting every item - improves efficiency

# disconnect from database
# (database/R resource)

dbDisconnect(con)
