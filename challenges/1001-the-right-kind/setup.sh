# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 16 files and 6 folders have "contract" in their name; 10 of the files in small letters only.
mkdir -p office/{contracts/{2025,2026,contract-templates},suppliers/Contracts,staff/old-contracts,rent/"Contract papers",letters/contract-talks}
awk '{ print "Scanned document" > ("office/" $0) }' <<'EOF'
contracts/2025/contract-nakamura.pdf
contracts/2025/contract-osei.pdf
contracts/2025/Contract-silva.pdf
contracts/2025/signatures.pdf
contracts/2026/contract-bergstrom.pdf
contracts/2026/contract-nakamura.pdf
contracts/2026/Contract-okafor.pdf
contracts/2026/price-agreement.pdf
contracts/contract-templates/checklist.txt
contracts/contract-templates/empty-contract.docx
contracts/how-we-file.txt
suppliers/Contracts/courier-contract.pdf
suppliers/Contracts/CONTRACT_PAPERBAGS.PDF
suppliers/Contracts/insurance.pdf
suppliers/phone-numbers.txt
staff/contract-dimitrov.pdf
staff/contract-haddad.pdf
staff/Contract-novak.pdf
staff/holiday-plan.txt
staff/old-contracts/contract-lindqvist.pdf
staff/old-contracts/references.pdf
rent/Contract papers/Shop Contract signed.pdf
rent/Contract papers/floor-plan.pdf
rent/garage-contract.pdf
rent/keys.txt
letters/contract-talks/minutes-march.txt
letters/contract-talks/minutes-april.txt
letters/thank-you.txt
suppliers/Contracts/Box maker Contract.pdf
welcome.txt
EOF
fix_owner
