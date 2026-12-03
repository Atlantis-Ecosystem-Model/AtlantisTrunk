#!/bin/bash
# Run the SETas example on Linux or macOS.
# Build and install Atlantis first (see the README), so that
# atlantisMerged is on your PATH. This is the same command that the
# GitHub CI workflow runs, but writing to outputFolder.

cd "$(dirname "$0")"

atlantisMerged -i INIT_VMPA_Jan2015.nc 0 -o outputSETAS.nc -r VMPA_setas_run_fishing_F_Trunk.prm -f VMPA_setas_force_fish_Trunk.prm -p VMPA_setas_physics.prm -b VMPA_setas_biol_fishing_Trunk.prm -m SETas_Migrations.csv -h VMPA_setas_harvest_F_Trunk.prm -s SETasGroupsDem.csv -q SETasFisheries.csv -d outputFolder
