package com.dynatrace.kafkatest.consumer;

import com.dynatrace.kafkatest.model.TestMessage;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Service;

@Service
public class MessageConsumer {

    private static final Logger log = LoggerFactory.getLogger(MessageConsumer.class);

    @KafkaListener(topics = "test-topic", groupId = "test-group")
    public void consumeMessage(TestMessage message) {
        log.info("📩 Message received: id={}, counter={}, message={}, timestamp={}", 
            message.getId(), 
            message.getCounter(), 
            message.getMessage(), 
            message.getTimestamp());
    }
}
