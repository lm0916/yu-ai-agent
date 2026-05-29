package com.yuaiagent.config;

import org.springframework.ai.chat.messages.AssistantMessage;
import org.springframework.ai.chat.model.ChatModel;
import org.springframework.ai.chat.model.ChatResponse;
import org.springframework.ai.chat.model.Generation;
import org.springframework.ai.chat.prompt.Prompt;
import org.springframework.ai.document.Document;
import org.springframework.ai.embedding.Embedding;
import org.springframework.ai.embedding.EmbeddingModel;
import org.springframework.ai.embedding.EmbeddingRequest;
import org.springframework.ai.embedding.EmbeddingResponse;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import reactor.core.publisher.Flux;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

@Configuration
@ConditionalOnProperty(prefix = "spring.ai.dashscope", name = "api-key", havingValue = "your-api-key")
public class LocalAiFallbackConfig {

    private static final int EMBEDDING_DIMENSIONS = 384;

    @Bean
    public ChatModel localChatModel() {
        return new ChatModel() {
            @Override
            public ChatResponse call(Prompt prompt) {
                String userText = prompt.getUserMessage() == null
                        ? prompt.getContents()
                        : prompt.getUserMessage().getText();
                String text = """
                        [Local development mode] Message received: %s

                        A real DashScope API key is not configured, so this local fallback response is used.
                        Configure spring.ai.dashscope.api-key in application.yml or an environment variable to use the real model.
                        """.formatted(userText);
                return new ChatResponse(List.of(new Generation(new AssistantMessage(text))));
            }

            @Override
            public Flux<ChatResponse> stream(Prompt prompt) {
                return Flux.just(call(prompt));
            }
        };
    }

    @Bean
    public EmbeddingModel localEmbeddingModel() {
        return new EmbeddingModel() {
            @Override
            public EmbeddingResponse call(EmbeddingRequest request) {
                List<Embedding> embeddings = new ArrayList<>();
                List<String> instructions = request.getInstructions();
                for (int i = 0; i < instructions.size(); i++) {
                    embeddings.add(new Embedding(embedText(instructions.get(i)), i));
                }
                return new EmbeddingResponse(embeddings);
            }

            @Override
            public float[] embed(Document document) {
                return embedText(document.getFormattedContent());
            }

            @Override
            public int dimensions() {
                return EMBEDDING_DIMENSIONS;
            }
        };
    }

    private static float[] embedText(String text) {
        float[] vector = new float[EMBEDDING_DIMENSIONS];
        if (text == null || text.isBlank()) {
            return vector;
        }
        byte[] bytes = text.toLowerCase().getBytes(StandardCharsets.UTF_8);
        for (int i = 0; i < bytes.length; i++) {
            int index = Byte.toUnsignedInt(bytes[i]) % EMBEDDING_DIMENSIONS;
            vector[index] += 1.0f + (i % 7) * 0.01f;
        }
        normalize(vector);
        return vector;
    }

    private static void normalize(float[] vector) {
        double sum = 0.0;
        for (float value : vector) {
            sum += value * value;
        }
        if (sum == 0.0) {
            return;
        }
        float norm = (float) Math.sqrt(sum);
        for (int i = 0; i < vector.length; i++) {
            vector[i] = vector[i] / norm;
        }
    }
}
