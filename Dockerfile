FROM ubuntu:22.04
RUN apt-get update && apt-get install -y cmake gcc-arm-none-eabi build-essential git python3 && rm -rf /var/lib/apt/lists/*
WORKDIR /dspico
COPY firmware_builder.sh .
RUN chmod +x firmware_builder.sh
ENTRYPOINT ["./firmware_builder.sh"]