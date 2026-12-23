{ \
  echo "EXPRESS TODAY"; \
  cat orders.txt | grep express; \
  echo "ALL ORDERS"; \
  cat orders.txt | wc -l; \
} | tee ~/briefing.txt
