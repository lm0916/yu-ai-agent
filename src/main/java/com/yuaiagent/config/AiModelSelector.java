package com.yuaiagent.config;

import org.springframework.ai.chat.model.ChatModel;
import org.springframework.ai.embedding.EmbeddingModel;
import org.springframework.context.ApplicationContext;

import java.util.Map;

public final class AiModelSelector {

    private AiModelSelector() {
    }

    public static ChatModel chatModel(ApplicationContext applicationContext, String dashscopeApiKey) {
        return selectModel(applicationContext, ChatModel.class, shouldUseLocalModel(dashscopeApiKey),
                "localChatModel", "dashscopeChatModel", "ollamaChatModel");
    }

    public static EmbeddingModel embeddingModel(ApplicationContext applicationContext, String dashscopeApiKey) {
        return selectModel(applicationContext, EmbeddingModel.class, shouldUseLocalModel(dashscopeApiKey),
                "localEmbeddingModel", "dashscopeEmbeddingModel", "ollamaEmbeddingModel");
    }

    private static boolean shouldUseLocalModel(String dashscopeApiKey) {
        return dashscopeApiKey == null || dashscopeApiKey.isBlank() || "your-api-key".equals(dashscopeApiKey);
    }

    private static <T> T selectModel(ApplicationContext applicationContext, Class<T> modelType,
                                    boolean preferLocal, String localBeanName,
                                    String dashscopeBeanName, String ollamaBeanName) {
        String[] preferredBeanNames = preferLocal
                ? new String[]{localBeanName, dashscopeBeanName, ollamaBeanName}
                : new String[]{dashscopeBeanName, localBeanName, ollamaBeanName};
        for (String beanName : preferredBeanNames) {
            if (applicationContext.containsBean(beanName)) {
                return applicationContext.getBean(beanName, modelType);
            }
        }
        Map<String, T> beans = applicationContext.getBeansOfType(modelType);
        if (beans.size() == 1) {
            return beans.values().iterator().next();
        }
        throw new IllegalStateException("No available " + modelType.getSimpleName() + " bean can be selected");
    }
}
