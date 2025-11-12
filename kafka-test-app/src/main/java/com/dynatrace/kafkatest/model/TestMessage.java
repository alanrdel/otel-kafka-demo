package com.dynatrace.kafkatest.model;

import java.time.LocalDateTime;

public class TestMessage {
    private String id;
    private String message;
    private LocalDateTime timestamp;
    private int counter;

    public TestMessage() {
    }

    public TestMessage(String id, String message, LocalDateTime timestamp, int counter) {
        this.id = id;
        this.message = message;
        this.timestamp = timestamp;
        this.counter = counter;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public LocalDateTime getTimestamp() {
        return timestamp;
    }

    public void setTimestamp(LocalDateTime timestamp) {
        this.timestamp = timestamp;
    }

    public int getCounter() {
        return counter;
    }

    public void setCounter(int counter) {
        this.counter = counter;
    }

    @Override
    public String toString() {
        return "TestMessage{" +
                "id='" + id + '\'' +
                ", message='" + message + '\'' +
                ", timestamp=" + timestamp +
                ", counter=" + counter +
                '}';
    }
}
