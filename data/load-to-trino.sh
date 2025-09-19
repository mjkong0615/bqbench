#!/opt/homebrew/Cellar/bash/5.3.3/bin/bash

source ./env
source ./tablesAndColumns

echo $PROJECT_ID
echo $TRINO_DATA_BASE_BUCKET

# ITER=1
# for key in ${!columns[@]}; do
#     value=${columns[$key]}
#     echo "$ITER: key:$key, value:$value"
#     let ITER=${ITER}+1
# done

create_folders_for_trino(){
    echo "Create csv folders"
    CSV_PATH=${DATA_SIZE_PREFIX}_${DATA_SIZE}/csv
    gcloud storage folders create --recursive gs://$TRINO_DATA_BASE_BUCKET/$CSV_PATH

    for tb in ${tables[@]};
    do  
        gcloud storage folders create --recursive gs://$TRINO_DATA_BASE_BUCKET/$CSV_PATH/$tb
    done

    echo "Create parquet folders"
    PARQUET_PATH=${DATA_SIZE_PREFIX}_${DATA_SIZE}/parquet
    gcloud storage folders create --recursive gs://$TRINO_DATA_BASE_BUCKET/${DATA_SIZE_PREFIX}_${DATA_SIZE}/parquet/

    for tb in ${tables[@]};
    do  
        gcloud storage folders create --recursive gs://$TRINO_DATA_BASE_BUCKET/$PARQUET_PATH/$tb
    done
}

create_folders_for_trino_parquet(){
    echo "Create parquet folders"
    PARQUET_PATH=${DATA_SIZE_PREFIX}_${DATA_SIZE}/parquet
    gcloud storage folders create --recursive gs://$TRINO_DATA_BASE_BUCKET/${DATA_SIZE_PREFIX}_${DATA_SIZE}/parquet/

    for tb in ${tables[@]};
    do  
        gcloud storage folders create --recursive gs://$TRINO_DATA_BASE_BUCKET/$PARQUET_PATH/$tb
    done
}

create_bucket(){
    gcloud storage buckets create --location $REGION gs://$BASE_BUCKET_NAME --uniform-bucket-level-access --enable-hierarchical-namespace 
}

create_csv_table(){

    CSV_PATH=${DATA_SIZE_PREFIX}_${DATA_SIZE}/csv

    for key in ${!columns[@]}; do
        value=${columns[$key]}
        gcloud dataproc jobs submit hive \
        --cluster $DATAPROC_CLUSTER_NAME \
        --region=$REGION \
        --execute "CREATE EXTERNAL TABLE $key{$value}
            ROW FORMAT DELIMITED 
            FIELDS TERMINATED BY ',' 
            STORED AS TEXTFILE
            location 'gs://$TRINO_DATA_BASE_BUCKET/$CSV_PATH/$key'
            TBLPROPERTIES ('skip.header.line.count'='1');"
    done
}

create_parquet_table(){
    PARQUET_PATH=${DATA_SIZE_PREFIX}_${DATA_SIZE}/parquet

    for key in ${!columns[@]}; do
        value=${columns[$key]}
        gcloud dataproc jobs submit hive \
        --cluster $DATAPROC_CLUSTER_NAME \
        --region=$REGION \
        --execute "CREATE EXTERNAL TABLE 1tparquet.$key($value)
            STORED AS PARQUET
            location 'gs://$TRINO_DATA_BASE_BUCKET/$PARQUET_PATH/$key'"
    done
}

load_parquet_to_trino(){
    PARQUET_PATH=${DATA_SIZE_PREFIX}_${DATA_SIZE}/parquet

    for key in ${!columns[@]}; do
        value=${columns[$key]}
        gcloud dataproc jobs submit hive \
        --cluster $DATAPROC_CLUSTER_NAME \
        --region=$REGION \
        --execute "INSERT OVERWRITE TABLE 1tparquet.$key
                    SELECT * FROM default.$key;"
    done
}
# create_bucket
#  create_folders_for_trino
# create_folders_for_trino_parquet
# create_parquet_table
# load_parquet_to_trino