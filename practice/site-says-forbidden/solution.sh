curl -i http://localhost:8080/sale/winter/
tail -n 2 /var/log/web/error.log
ps -eo user,args | grep '[t]cpsvd'
namei -l ~/site/sale/winter/index.html
chmod o+rx ~/site/sale
curl -i http://localhost:8080/sale/winter/
