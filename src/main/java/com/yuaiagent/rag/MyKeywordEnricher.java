package com.yuaiagent.rag;

import jakarta.annotation.Resource;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.ai.chat.model.ChatModel;
import org.springframework.ai.document.Document;
import org.springframework.ai.model.transformer.KeywordMetadataEnricher;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * 基于 AI 的文档元信息增强器（为文档补充元信息）
 */
@Component
public class MyKeywordEnricher {

    @Resource
    private ChatModel dashscopeChatModel;

    @Value("${spring.ai.dashscope.api-key:}")
    private String dashscopeApiKey;

    public List<Document> enrichDocuments(List<Document> documents) {
        if (dashscopeApiKey.isBlank() || "your-api-key".equals(dashscopeApiKey)) {
            return documents;
        }
        KeywordMetadataEnricher keywordMetadataEnricher = new KeywordMetadataEnricher(dashscopeChatModel, 5);
        return  keywordMetadataEnricher.apply(documents);
    }
}
