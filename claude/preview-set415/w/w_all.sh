# set 415w: w_all.sh <list file> <games at once> : every line = "<tag> <script> <args>"; one short result line per game in s415w/all.txt
D=$(cd "$(dirname "$0")/.." && pwd -W); export P=$D MAX=400
xargs -P ${2:-6} -L 1 bash "$D/w/w_run.sh" < "$1" > "D:/GitHub/automon-scratch/s415w/all_$(basename $1).txt" 2>&1
