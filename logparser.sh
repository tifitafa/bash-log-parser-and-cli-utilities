#!/bin/bash



# Verify that the user provides exactly two arguments
if [ "$#" -ne 2 ]; then
    echo "Error: Invalid number of arguments."
    echo "Usage: ./logparser.sh [input_file.csv] [output_file.csv]"
    exit 1 # Terminate with appropriate error code 
fi

#Defining input file and output file as varibles 
INPUT_FILE="$1"
OUTPUT_FILE="$2"

# Check if the specified input file exists in the directory 
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: Input file '$INPUT_FILE' not found."
    exit 2
fi

echo "Processing..." 

# using awk command to process the inputed file 
awk -F, '
BEGIN { 
    OFS=","; 
    # Print the six-column header 
    print "IP,Date,Method,URL,Protocol,Status";
}
{
    # Column 1: IP is taken directly from the first column 
    ip = $1;
    
    # Column 2: Date
    # split $2 at the colon to separate date from time
    split($2, date_parts, ":");
    # substr removes the leading "[" bracket 
    clean_date = substr(date_parts[1], 2);
    
    # Columns 3, 4, 5: Split the raw request field 
    # This splits "GET /index.php HTTP/1.1" by spaces
    split($3, req, " ");
    method = req[1];
    url = req[2];
    protocol = req[3];
    
    # Column 6: Status
    status = $4;

    # Output reformatted fields to the user-defined output file
    print ip, clean_date, method, url, protocol, status;
    
}' "$INPUT_FILE" > "$OUTPUT_FILE"

#count the records in the created file 
# Subtracting 1 to remove the header row
total_records=$(($(wc -l < "$OUTPUT_FILE") - 1))
echo "$total_records records processed." # Display total processed 
exit 0