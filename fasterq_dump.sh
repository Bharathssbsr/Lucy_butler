# Detect run type once outside the loop
if grep -iq "single" SRA_IDs.txt; then
  RUN_TYPE="single"
elif grep -iq "paired" SRA_IDs.txt; then
  RUN_TYPE="paired"
else
  echo "Run type not detected in SRA_IDs.txt"
  exit 1
fi

# Loop through IDs using a for loop
for x in $(cat SRA_IDs.txt); do
  if [[ "$RUN_TYPE" == "single" ]]; then
    if [[ ! -f "${x}.fastq" ]]; then
      echo "${x}.fastq does not exist"
      echo "Retrieving single-end fastq from SRA using fasterq-dump"
      fasterq-dump "$x" --progress -e $(nproc)
      #removing tmp folders to save space
      rm -rf $(ls | grep -i '.tmp.')
      # removing the directory containing sra as already corresponding fastq files have been generated
      rm -rf "$x"/
    else
      echo "${x}.fastq exists"
      # removing the directory containing sra as already corresponding fastq files have been generated
      rm -rf "$x"/
    fi
  else
    if [[ ! -f "${x}_1.fastq" || ! -f "${x}_2.fastq" ]]; then
      echo "${x}_1.fastq or ${x}_2.fastq does not exist"
      echo "Retrieving paired-end fastq from SRA using fasterq-dump"
      fasterq-dump "$x" --split-files --progress -e $(nproc)
      #removing tmp folders to save space
      rm -rf $(ls | grep -i '.tmp.')
      # removing the directory containg sra as already correspoding fastq files have been generated
      rm -rf "$x"/
    else
      echo "${x}_1.fastq and ${x}_2.fastq exist"
      # removing the directory containg sra as already corresponding fastq files have been generated
      rm -rf "$x"/
    fi
  fi
done

# Move fastq files into fastq directory
mkdir -p fastq
echo "Moving the fastq files to fastq directory"
mv *.fastq fastq 2>/dev/null

