# shellcheck disable=SC2016,SC2034
code=TRK-2027-0314-LIS-88412
mkdir ~/parcels/'$code'
echo 'Parcel $code' > ~/parcels/'$code'/label.txt
echo '$code packed' >> ~/parcels/log.txt
