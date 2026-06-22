import ballerina/ai;
import ballerinax/ai.openai;
import ballerinax/ai.pinecone;
import ballerinax/googleapis.drive;
import ballerinax/pinecone.vector;

final drive:Client driveClient = check new ({
    auth: {
        token: GoogleDriveToken
    }
});

final ai:TextDataLoader aiTextdataloader = check new (PolicyFile);
final pinecone:VectorStore pineconeVectorstore = check new (PineconeIndexUrl, PineconeApiKey);
final openai:EmbeddingProvider openaiEmbeddingprovider = check new (OpenAIToken, "text-embedding-ada-002");
final ai:VectorKnowledgeBase aiVectorknowledgebase = new (pineconeVectorstore, openaiEmbeddingprovider, aiGenericrecursivechunker);
final vector:Client vectorClient = check new ({apiKey: PineconeApiKey}, PineconeIndexUrl);
final openai:ModelProvider openaiModelprovider = check new (OpenAIToken, "gpt-4o");

final AiMcpbasetoolkit aiMcpbasetoolkit = check new ("http://localhost:8083/employeeData");

final ai:Wso2ModelProvider aiWso2modelprovider = check ai:getDefaultModelProvider();
final ai:GenericRecursiveChunker aiGenericrecursivechunker = new (1500, 500, "SENTENCE");
