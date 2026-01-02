#!/bin/bash
readonly LEFTROOT="/media/matt/data/"
readonly RITEROOT="/media/matt/Data-Backup/"
readonly ITEM="${1#/*/*/*/}"  # https://unix.stackexchange.com/questions/453700/split-a-path-to-file
# readonly LEFTROOT="/home/mkubisa1/bin/diff-test/a-diff/"
# readonly RITEROOT="/home/mkubisa1/bin/diff-test/b-diff/"
# readonly ITEM="${1#/*/*/*/*/*/}"

# validate proper usage
if [ "$#" -ne 1 ]; then # $# = number of arguments given
    echo "Usage: $0 <item>, where <item> is in both $LEFTROOT and $RITEROOT"
    exit 1
fi

# validate existence of data drives
if [ ! -e "$LEFTROOT" ] || [ ! -e "$RITEROOT" ]; then
    echo "One of the data drives is not mounted."
    exit 1
fi

# validate input folder is a data folder
if [[ $1 == $LEFTROOT* ]] || [[ $1 == $RITEROOT* ]]; then
    readonly LEFTFOL="$LEFTROOT$item" 
    readonly RITEFOL="$RITEROOT$item"
else
    printf "Given item must be in $LEFTROOT or $RITEROOT\n"
    printf "Given item is $1\n"
    exit 1
fi

# perform diff
date +"%Y-%m-%d %H:%M:%S"       # https://unix.stackexchange.com/questions/164826/date-command-iso-8601-option
printf "comparing $LEFTFOL and $RITEFOL\n\n"
exit
diff -rq "$LEFTFOL" "$RITEFOL"  # https://www.gnu.org/software/diffutils/manual/html_node/diff-Options.html
printf "\ndiff return code is $?\n"
exit 0

# to create global alias for this script:
# 1. open ~/.bashrc
# 2. add line: alias ctb="/.../script_name.sh"