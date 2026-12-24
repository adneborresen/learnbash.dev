# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p parcels/TRK-2027-0312-OSL-88397 parcels/TRK-2027-0313-ROM-88405
printf 'Parcel TRK-2027-0312-OSL-88397\n' > parcels/TRK-2027-0312-OSL-88397/label.txt
printf 'Parcel TRK-2027-0313-ROM-88405\n' > parcels/TRK-2027-0313-ROM-88405/label.txt
printf '%s packed\n' TRK-2027-0312-OSL-88397 TRK-2027-0313-ROM-88405 > parcels/log.txt
keep parcels/log.txt
fix_owner
