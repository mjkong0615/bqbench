#!/usr/bin/env bash
#
# Copyright 2022 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
#
# Utility script to launch a sequential (single user) BigQuery test on JMeter
#
# Usage:
# Modify variables for JMeter and BQ JDBC driver path, and
#      Google Cloud project ID
# The "-s NUM_SLOTS" parameter is just indicative, it will be used only for 
#      file names and will be passed to JMeter as query metadata.
#      You can use a string like "on-demand" for non-slot-reservation runs
#
# The JMX referenced in this script adds a suffix to the base query file
#      provided, so every JMeter thread uses its own query file. 
# 
# Run: ./run_sequential_tpcds_jdbc.sh -l NUM_LOOPS -s NUM_SLOTS


# Optional: Quota safety check: error if the current account is not the intended
# 
#ACCOUNT="USER@ORGANIZATION.COM"
#if [ $(gcloud config list account --format "value(core.account)") != $ACCOUNT ]
#   then
#       echo "Account is not ${ACCOUNT}"
#       exit -1
#fi

NUM_THREADS=1
LOOPS=1
PROJECT_ID=$(gcloud config get-value project)
#TEST_RUN_ID="test_run_seq_${SLOTS}slots_$(date +%Y%m%d%H%M)"
TEST_RUN_ID="test_run_seq_$(date +%Y%m%d%H%M)"

default_catalog=hive
default_schema=1tparquet

RESULTS_FILE=./results/${TEST_RUN_ID}.txt
ERRORS_FILE=./errors/errors_${TEST_RUN_ID}.csv
#QUERY_FILE=./queries/bigquery_tpcds30_queries.csv
QUERY_FILE=./queries/99_tpcds_queries.csv
NUM_QUERIES=103  # Number of queries to run from the input file
#QUERY_FILE=./queries/select1_query.csv
#NUM_QUERIES=50  # Number of queries to run from the input file

JMETER_HOME=./jmeter
JDBC_DRIVER_PATH=./bqjdbc

JMETER_COMMAND="${JMETER_HOME}/bin/jmeter -n -l /tmp/sample_jmeter_log \
-t trino-99-jdbc.jmx \
-Llog_level.jmeter.protocol.jdbc=TRACE \
-Jdefault_catalog=${default_catalog} \
-Jdefault_schema=${default_schema} \
-Jtpcds_csv_query_path=${QUERY_FILE} \
-Jerror_csv_path=${ERRORS_FILE} \
-Jrun_id=${TEST_RUN_ID} \
-Jnum_loops=${NUM_QUERIES} \
-Jtpcds_trino_num_users=${NUM_THREADS} \
-Jthread_duration=36000 \
-Jramp_time=0 2>&1 | tee -a ${RESULTS_FILE}"

header()
{
  echo "+----------------------------------------------------------------------------------+"
  printf "| %-80s |\n" "`date`"
  echo "|                                                                                  |"
  printf "|`tput bold` %-80s `tput sgr0`|\n" "$@"
  printf "| %-80s |\n" "Output: ${RESULTS_FILE}"
  printf "| %-80s |\n" "Errors: ${ERRORS_FILE}"
  echo "|                                                                                  |"
echo "+----------------------------------------------------------------------------------+"
}

footer()
{
  echo "\n+----------------------------------------------------------------------------------+\n"
}


for N in $(seq ${LOOPS})
do
	header "Loop #$N, . Run: ${TEST_RUN_ID}" 2>&1 | tee -a ${RESULTS_FILE}
	echo -e "\nJMeter Command: ${JMETER_COMMAND}\n" 2>&1 | tee -a ${RESULTS_FILE}
	eval ${JMETER_COMMAND}
	footer
done 

