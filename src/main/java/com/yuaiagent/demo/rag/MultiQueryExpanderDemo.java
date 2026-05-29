package com.yuaiagent.demo.rag;

import com.yuaiagent.config.AiModelSelector;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.chat.model.ChatModel;
import org.springframework.ai.rag.Query;
import org.springframework.ai.rag.preretrieval.query.expansion.MultiQueryExpander;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.ApplicationContext;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * 查询扩展器 Demo
 */
@Component
public class MultiQueryExpanderDemo {

    private final ChatClient.Builder chatClientBuilder;

    public MultiQueryExpanderDemo(ApplicationContext applicationContext,
                                  @Value("${spring.ai.dashscope.api-key:}") String dashscopeApiKey) {
        ChatModel chatModel = AiModelSelector.chatModel(applicationContext, dashscopeApiKey);
        this.chatClientBuilder = ChatClient.builder(chatModel);
    }

    public List<Query> expand(String query) {
        MultiQueryExpander queryExpander = MultiQueryExpander.builder()
                .chatClientBuilder(chatClientBuilder)
                .numberOfQueries(3)
                .build();
        List<Query> queries = queryExpander.expand(new Query("什么是 AI 智能体？"));
        return queries;
    }
}
