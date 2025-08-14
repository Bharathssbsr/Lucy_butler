fastq_retriever(){
   if [[ "$1" == "-h" || "$1" == "--help" ]]; then
      cat << EOF
Usage: fastq_retriever [-h|--help]

Description:
   Runs the complete FASTQ retrieval pipeline and tries to resume from where it stopped.

Scripts executed:
   All these files require SRA_IDs.txt file, which contains SRR_ids.
   prefetch.sh               - Downloads SRA files using prefetch
   fasterq_dumb.sh           - Converts SRA files to FASTQ
   verify_fastq_downloads.sh - Verifies and organizes FASTQ files

Example:
   fastq_retriever           # Runs the full pipeline
   fastq_retriever -h        # Shows this help message
EOF
      return 0
   fi

   ./prefetch.sh
   ./fasterq_dumb.sh
   ./verify_fastq_downloads.sh
}
