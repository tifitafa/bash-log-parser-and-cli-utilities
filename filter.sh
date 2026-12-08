#!/bin/bash


#Verifies if there are 3 inputs i.e the ram storage and file
if [ $# -ne 3 ]; then 
    echo "Error: Please provide 3 arguments."
    echo "Filter.sh requires [ram],[storage] and [filename]"
    exit 1 
fi

#Assigning variables 
Ram_rq=$1
Storage_rq=$2
Input_file=$3

#To verify if the file exists.
if [ ! -f "$Input_file" ]; then
    echo "Error: The file '$Input_file' does not exist in this directory"
    exit 1
fi

#defining the temp file
TEMP_DATA="temp.matches"

#Check for ram and storage in the relevant file 
tail -n +2 "$Input_file" | grep ",[[:space:]]*$Ram_rq,[[:space:]]*$Storage_rq," > "$TEMP_DATA"

#Counting the total matches from the searches
TOTAL_RESULTS=$(grep -c "" "$TEMP_DATA")

#When there are no results after the search
if [ "$TOTAL_RESULTS" -eq 0 ]; then
    echo "0 devices were found with the ${Ram_rq}GB and ${Storage_rq}GB storage."
    rm "$TEMP_DATA"
    exit 0 
fi

#display total count of devices after search
echo "$TOTAL_RESULTS devices were found with ${Ram_rq}GB RAM and ${Storage_rq}GB storage."

#get the brands then sort and count unique brands 

cut -d',' -f2 "$TEMP_DATA" | sort | uniq -c 

#Print table column names 
printf "%-15s | %-20s | %-15s | %-10s\n" "BRAND" "MODEL" "COLOUR" "PRICE"

# This line will help read the parse the file
while IFS=',' read -r FULL_NAME BRAND MODEL RAM STORAGE COLOUR PRICE; do
    printf "%-15s | %-20s | %-15s | \$%s\n" "$BRAND" "$MODEL" "$COLOUR" "$PRICE"
done < "$TEMP_DATA"

rm "$TEMP_DATA"
exit 0 





 