package com.dynatrace.kafkatest.producer;

import com.dynatrace.kafkatest.model.TestMessage;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

@Service
public class MessageProducer {

    private static final Logger log = LoggerFactory.getLogger(MessageProducer.class);
    private final KafkaTemplate<String, TestMessage> kafkaTemplate;
    private final AtomicInteger counter = new AtomicInteger(0);
    private static final String TOPIC = "test-topic";

    public MessageProducer(KafkaTemplate<String, TestMessage> kafkaTemplate) {
        this.kafkaTemplate = kafkaTemplate;
    }

    @Scheduled(fixedRate = 5000) // Produz mensagem a cada 5 segundos
    public void sendMessage() {
        int count = counter.incrementAndGet();
        
        TestMessage message = new TestMessage(
            UUID.randomUUID().toString(),
            "Test message from producer",
            LocalDateTime.now(),
            count
        );

        kafkaTemplate.send(TOPIC, message.getId(), message)
            .whenComplete((result, ex) -> {
                if (ex == null) {
                    log.info("✅ Message sent successfully: counter={}, offset={}", 
                        count, result.getRecordMetadata().offset());
                } else {
                    log.error("❌ Failed to send message: counter={}", count, ex);
                }
            });
    }
}
