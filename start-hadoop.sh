#!/bin/bash
service ssh start

if [ "$HOSTNAME" = "namenode" ]; then
    echo "I am NameNode. Initializing..."
    
    if [ ! -d "/hadoop/dfs/name/current" ]; then
        echo "Formatting NameNode..."
        $HADOOP_HOME/bin/hdfs namenode -format -force
    fi

    # Start NameNode & YARN ResourceManager
    $HADOOP_HOME/bin/hdfs --daemon start namenode
    $HADOOP_HOME/bin/yarn --daemon start resourcemanager
    
    # Start HBase Master (nếu đã cài)
    # $HBASE_HOME/bin/hbase-daemon.sh start master

else
    echo "I am DataNode ($HOSTNAME). Initializing..."
    
    # Start DataNode & YARN NodeManager
    $HADOOP_HOME/bin/hdfs --daemon start datanode
    $HADOOP_HOME/bin/yarn --daemon start nodemanager
    
fi

tail -f /dev/null