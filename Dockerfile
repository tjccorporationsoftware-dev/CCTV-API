# 1. ใช้ Node.js เวอร์ชั่น 20 (ตัวเบา)
FROM node:20-slim

# 2. ติดตั้งโปรแกรมพื้นฐาน และ FFmpeg
RUN apt-get update && apt-get install -y \
    ffmpeg \
    wget \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 3. ดาวน์โหลด Go2RTC เวอร์ชั่น Linux (AMD64)
# (ถ้า Server เป็น ARM เช่น Raspberry Pi ให้เปลี่ยน link เป็น version arm64)
RUN wget https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_amd64 -O /usr/local/bin/go2rtc \
    && chmod +x /usr/local/bin/go2rtc

# 4. ตั้งค่าโฟลเดอร์ทำงาน
WORKDIR /app

# 5. Copy ไฟล์ package.json และติดตั้ง modules
COPY package*.json ./
RUN npm install --production

# 6. Copy โค้ดทั้งหมดเข้า Server
COPY . .

# 7. สร้าง Script สำหรับรันโปรแกรม (แทน start-cctv.bat)
RUN echo '#!/bin/sh' > start.sh && \
    echo 'echo "Starting Go2RTC..."' >> start.sh && \
    echo 'go2rtc &' >> start.sh && \
    echo 'echo "Starting Node Server..."' >> start.sh && \
    echo 'node server.js' >> start.sh && \
    chmod +x start.sh

# 8. เปิด Port (แก้ตาม config จริงของคุณ)
# Port 3000 = Web Node, 1984 = Go2RTC API, 8554 = RTSP
EXPOSE 3000 1984 8554

# 9. สั่งรันเมื่อเริ่ม Container
CMD ["./start.sh"]