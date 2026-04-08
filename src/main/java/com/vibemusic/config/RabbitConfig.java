package com.vibemusic.config;

import org.springframework.amqp.core.Queue;
import org.springframework.amqp.rabbit.connection.CachingConnectionFactory;
import org.springframework.amqp.rabbit.connection.ConnectionFactory;
import org.springframework.amqp.rabbit.core.RabbitAdmin;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.amqp.support.converter.Jackson2JsonMessageConverter;
import org.springframework.amqp.support.converter.MessageConverter;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * ============================================
 * RabbitMQ 队列配置
 * PC-A (消息队列核心)
 *
 * 功能：
 * - 定义音频任务队列
 * - 解耦 PC-A 和 PC-B 的通信
 * - 支持异步任务处理
 * ============================================
 */
@Configuration
public class RabbitConfig {

    // 音频任务队列名称（听歌识曲）
    public static final String AUDIO_TASK_QUEUE = "audio_task_queue";

    // 任务状态队列（PC-B 通知 PC-A 任务完成）
    public static final String AUDIO_RESULT_QUEUE = "audio_result_queue";

    // RVC 声音克隆任务队列
    public static final String RVC_TASK_QUEUE = "rvc_task_queue";

    // RVC 声音克隆结果队列
    public static final String RVC_RESULT_QUEUE = "rvc_result_queue";

    @Value("${spring.rabbitmq.host:localhost}")
    private String rabbitHost;

    @Value("${spring.rabbitmq.port:5672}")
    private int rabbitPort;

    @Value("${spring.rabbitmq.username:guest}")
    private String rabbitUsername;

    @Value("${spring.rabbitmq.password:guest}")
    private String rabbitPassword;

    /**
     * 创建 RabbitMQ 连接工厂
     */
    @Bean
    public ConnectionFactory connectionFactory() {
        CachingConnectionFactory factory = new CachingConnectionFactory();
        factory.setHost(rabbitHost);
        factory.setPort(rabbitPort);
        factory.setUsername(rabbitUsername);
        factory.setPassword(rabbitPassword);
        // 启用消息确认
        factory.setPublisherConfirmType(CachingConnectionFactory.ConfirmType.CORRELATED);
        factory.setPublisherReturns(true);
        System.out.println(">>> [RabbitMQ] 连接工厂已创建: " + rabbitHost + ":" + rabbitPort);
        return factory;
    }

    /**
     * 创建 RabbitAdmin
     * 用于自动声明队列
     */
    @Bean
    public RabbitAdmin rabbitAdmin(ConnectionFactory connectionFactory) {
        RabbitAdmin admin = new RabbitAdmin(connectionFactory);
        admin.setAutoStartup(true);
        System.out.println(">>> [RabbitMQ] RabbitAdmin 已创建");
        return admin;
    }

    /**
     * 创建 JSON 消息转换器
     * 将 Map 对象自动转换为 JSON 字符串传输
     */
    @Bean
    public MessageConverter jsonMessageConverter() {
        System.out.println(">>> [RabbitMQ] JSON 消息转换器已创建");
        return new Jackson2JsonMessageConverter();
    }

    /**
     * 创建 RabbitTemplate
     * 配置 JSON 消息转换器
     */
    @Bean
    public RabbitTemplate rabbitTemplate(ConnectionFactory connectionFactory, MessageConverter jsonMessageConverter) {
        RabbitTemplate template = new RabbitTemplate(connectionFactory);
        template.setMessageConverter(jsonMessageConverter);
        template.setMandatory(true);
        System.out.println(">>> [RabbitMQ] RabbitTemplate 已创建（使用 JSON 转换器）");
        return template;
    }

    /**
     * 创建音频任务队列
     * durable: true 代表消息持久化，重启 RabbitMQ 任务也不会丢失
     */
    @Bean
    public Queue audioTaskQueue() {
        Queue queue = new Queue(AUDIO_TASK_QUEUE, true);
        System.out.println(">>> [RabbitMQ] 任务队列已定义: " + AUDIO_TASK_QUEUE);
        return queue;
    }

    /**
     * 创建结果通知队列
     * PC-B 完成任务后通过这个队列通知 PC-A
     */
    @Bean
    public Queue audioResultQueue() {
        Queue queue = new Queue(AUDIO_RESULT_QUEUE, true);
        System.out.println(">>> [RabbitMQ] 结果队列已定义: " + AUDIO_RESULT_QUEUE);
        return queue;
    }

    /**
     * 创建 RVC 声音克隆任务队列
     */
    @Bean
    public Queue rvcTaskQueue() {
        Queue queue = new Queue(RVC_TASK_QUEUE, true);
        System.out.println(">>> [RabbitMQ] RVC 任务队列已定义: " + RVC_TASK_QUEUE);
        return queue;
    }

    /**
     * 创建 RVC 声音克隆结果队列
     */
    @Bean
    public Queue rvcResultQueue() {
        Queue queue = new Queue(RVC_RESULT_QUEUE, true);
        System.out.println(">>> [RabbitMQ] RVC 结果队列已定义: " + RVC_RESULT_QUEUE);
        return queue;
    }
}
