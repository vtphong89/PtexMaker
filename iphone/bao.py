# Ghi kết quả ra trang của lần chạy trên GitHub: python3 bao.py <error|notice> <tệp>
import os, sys
chu = open(sys.argv[2], encoding='utf-8', errors='replace').read()[-21000:] if os.path.exists(sys.argv[2]) else 'không có nhật ký'
for i in range(0, len(chu), 3000):
    print(f'::{sys.argv[1]} title=iPhone {i // 3000 + 1}::' + chu[i:i + 3000].replace('%', '%25').replace('\r', '%0D').replace('\n', '%0A'))
