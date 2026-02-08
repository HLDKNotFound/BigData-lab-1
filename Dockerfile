FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Ho_Chi_Minh

RUN sed -i 's/http:\/\/archive.ubuntu.com\/ubuntu\//http:\/\/vn.archive.ubuntu.com\/ubuntu\//g' /etc/apt/sources.list \
 && sed -i 's/http:\/\/security.ubuntu.com\/ubuntu\//http:\/\/vn.archive.ubuntu.com\/ubuntu\//g' /etc/apt/sources.list

RUN apt-get update && apt-get install -y \
    openjdk-8-jdk \
    openssh-server \
    pdsh \
    curl \
    net-tools \
    vim \
    tzdata \
    gnupg2 \
    scala \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

RUN curl -fSL --retry 3 https://dlcdn.apache.org/hadoop/common/hadoop-3.3.6/hadoop-3.3.6.tar.gz -o hadoop.tar.gz && \
    tar -xzf hadoop.tar.gz && \
    mv hadoop-3.3.6 /usr/local/hadoop && \
    rm hadoop.tar.gz

ENV JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
ENV HADOOP_HOME=/usr/local/hadoop
ENV HADOOP_CONF_DIR=$HADOOP_HOME/etc/hadoop
ENV PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin

ENV PDSH_RCMD_TYPE=ssh
ENV HDFS_NAMENODE_USER=root
ENV HDFS_DATANODE_USER=root
ENV HDFS_SECONDARYNAMENODE_USER=root
ENV YARN_RESOURCEMANAGER_USER=root
ENV YARN_NODEMANAGER_USER=root

RUN mkdir -p /root/.ssh
RUN ssh-keygen -t rsa -P '' -f /root/.ssh/id_rsa && \
    cat /root/.ssh/id_rsa.pub >> /root/.ssh/authorized_keys && \
    chmod 600 /root/.ssh/authorized_keys
RUN echo "Host *\n\tStrictHostKeyChecking no\n\tUserKnownHostsFile=/dev/null" > /root/.ssh/config && \
    chmod 600 /root/.ssh/config

COPY config/* $HADOOP_CONF_DIR/
COPY start-hadoop.sh /start-hadoop.sh
RUN chmod +x /start-hadoop.sh

EXPOSE 9870 9000 9864 8088 8042

CMD ["/start-hadoop.sh"]