FROM ubuntu:22.04

RUN useradd -m -s /bin/bash Mohan && \
    useradd -m -s /bin/bash Uma && \
    useradd -m -s /bin/bash Shikha && \
    useradd -m -s /bin/bash Mayank

RUN mkdir -p /Data/Ninjas/Mohan /Data/Ninjas/Uma \
    /Data/Ninjas/Shikha /Data/Ninjas/Mayank

RUN echo "Mohan's file" > /Data/Ninjas/Mohan/file.txt && \
    echo "Uma's file" > /Data/Ninjas/Uma/file.txt && \
    echo "Shikha's file" > /Data/Ninjas/Shikha/file.txt && \
    echo "Mayank's file" > /Data/Ninjas/Mayank/file.txt

RUN chown -R Mohan:Mohan /Data/Ninjas/Mohan && \
    chown -R Uma:Uma /Data/Ninjas/Uma && \
    chown -R Shikha:Shikha /Data/Ninjas/Shikha && \
    chown -R Mayank:Mayank /Data/Ninjas/Mayank && \
    chmod 755 /Data /Data/Ninjas /Data/Ninjas/* && \
    chmod 644 /Data/Ninjas/*/file.txt

USER Mohan
WORKDIR /Data/Ninjas
CMD ["sleep", "infinity"]
