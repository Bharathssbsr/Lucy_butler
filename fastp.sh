# Check if marker file already exists
if [[ -f fastp_marker ]]; then
    echo -e "\e[32mfastp has finished adapter removal and QC previously. Exiting program.\e[0m"
    exit 0
fi

# Detect run type first
if grep -iq "single" SRA_IDs.txt; then
  RUN_TYPE="single"
elif grep -iq "paired" SRA_IDs.txt; then
  RUN_TYPE="paired"
else
  echo "Run type not detected in SRA_IDs.txt"
  exit 1
fi

# Directory for trimmed fastq
mkdir -p fastq_trimmed

# Use only half of available cores
HALF_CORES=$(( $(nproc) / 2 ))

# Run fastp after fasterq-dump
if [[ "$RUN_TYPE" == "single" ]]; then
    fq_files=(fastq/*.fastq)
    if [[ ${#fq_files[@]} -eq 0 ]]; then
        echo -e "\e[31mNo FASTQ files found in the fastq directory. Exiting.\e[0m"
        exit 1
    fi

    for fq in "${fq_files[@]}"; do
        base=$(basename "$fq" .fastq)
        # Remove partially processed files if they exist
        if [[ -f "fastq_trimmed/${base}_trimmed.fastq" ]]; then
            echo -e "\e[33mPartial or complete output exists for ${base}, removing and starting over.\e[0m"
            rm -f "fastq_trimmed/${base}_trimmed.fastq" "fastq_trimmed/${base}_fastp_report.html" "fastq_trimmed/${base}_fastp_report.json"
        fi
        fastp \
        -i "$fq" \
        -o "fastq_trimmed/${base}_trimmed.fastq" \
        -h "fastq_trimmed/${base}_fastp_report.html" \
        -j "fastq_trimmed/${base}_fastp_report.json" \
        -w $HALF_CORES
    done
else
    fq1_files=(fastq/*_1.fastq)
    if [[ ${#fq1_files[@]} -eq 0 ]]; then
        echo -e "\e[31mNo paired FASTQ files found in the fastq directory. Exiting.\e[0m"
        exit 1
    fi

    for fq1 in "${fq1_files[@]}"; do
        base=$(basename "$fq1" _1.fastq)
        fq2="fastq/${base}_2.fastq"
        # Remove partially processed files if they exist
        if [[ -f "fastq_trimmed/${base}_1_trimmed.fastq" || -f "fastq_trimmed/${base}_2_trimmed.fastq" ]]; then
            echo -e "\e[33mPartial or complete paired output exists for ${base}, removing and starting over.\e[0m"
            rm -f "fastq_trimmed/${base}_1_trimmed.fastq" "fastq_trimmed/${base}_2_trimmed.fastq" "fastq_trimmed/${base}_fastp_report.html" "fastq_trimmed/${base}_fastp_report.json"
        fi
        fastp \
        -i "$fq1" \
        -I "$fq2" \
        -o "fastq_trimmed/${base}_1_trimmed.fastq" \
        -O "fastq_trimmed/${base}_2_trimmed.fastq" \
        -h "fastq_trimmed/${base}_fastp_report.html" \
        -j "fastq_trimmed/${base}_fastp_report.json" \
        -w $HALF_CORES
    done
fi

# Ensure marker file is created only after all fastp jobs complete successfully
if [[ $? -eq 0 ]]; then
    touch ./fastp_marker
    echo -e "\e[32mfastp trimming has finished the job\e[0m"
else
    echo -e "\e[31mfastp encountered errors. Partial outputs removed, no marker file created.\e[0m"
fi

