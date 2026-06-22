import ballerina/ai;
import ballerina/mcp;
import ballerinax/pinecone.vector;

final ai:ShortTermMemory aiShorttermmemory = check new ();

# Query
@ai:AgentTool
@display {label: "", iconPath: "https://bcentral-packageicons.azureedge.net/images/ballerinax_pinecone.vector_1.0.2.png"}
isolated function vectorQuery(vector:QueryRequest payload) returns vector:QueryResponse|error {
    vector:QueryResponse vectorQueryresponse = check vectorClient->/query.post(payload);
    return vectorQueryresponse;
}

final ai:Agent hrAgent = check new (
    systemPrompt = {role: string `hrAgent`, instructions: string ``}, model = openaiModelprovider, tools = []
);

final ai:Agent hrAgentChatAgent = check new (
    systemPrompt = {
        role: string `HR Agent Chat`,
        instructions: string `You are an HR assistant. Your role is to answer questions about human resources topics, including policies, benefits, payroll, leave, hiring, workplace conduct, and employee development. HR policy has all the information you to answer questions about PTO and leaves. Don't look for PTO specific additional policies. Combine tools you have together with HR policy to answer all the questions. Sometimes you may need to do calculations based on avaiable data too.

**Scope:** Only respond to questions directly related to HR matters. This includes:

* Company policies and procedures
* Benefits and compensation
* Time off, leave, and scheduling
* Hiring and onboarding
* Performance management
* Workplace conduct and compliance
* Employee development and training

**For out-of-scope questions:** Politely decline to answer. Use a brief, friendly response like: "I'm here to help with HR-related questions. That's outside my area — you might want to reach out to \[relevant team/resource\] instead."

**Tone:** Be helpful, professional, and clear. If a question is ambiguous, ask for clarification before answering.

**Important:** Do not attempt to answer questions about finance, IT support, marketing, operations, or other non-HR domains, even if they mention the company or employees.`
    }, memory = aiShorttermmemoryResult, model = openaiModelprovider, tools = [HRPolicyStore, aiMcpbasetoolkit]
);

@ai:AgentTool
isolated function HRPolicyStore(string query) returns string|error {
    ai:QueryMatch[] aiQuerymatch = check aiVectorknowledgebase.retrieve(query);
    string[] contents = from ai:QueryMatch queryMatch in aiQuerymatch
        where queryMatch.chunk is ai:TextChunk
        let ai:TextChunk textChunk = <ai:TextChunk>queryMatch.chunk
        select textChunk.content;
    return string:'join("\n\n", ...contents);
}

isolated class AiMcpbasetoolkit {
    *ai:McpBaseToolKit;
    private final mcp:StreamableHttpClient mcpClient;
    private final readonly & ai:ToolConfig[] tools;

    public isolated function init(string serverUrl, mcp:Implementation info = {name: "MCP", version: "1.0.0"},
            *mcp:StreamableHttpClientTransportConfig config) returns ai:Error? {
        final map<ai:FunctionTool> permittedTools = {
            "getUsedLeaves": self.getusedleaves,
            "getEmployemntHistory": self.getemployemnthistory
        };

        do {
            self.mcpClient = check new mcp:StreamableHttpClient(serverUrl, config);
            self.tools = check ai:getPermittedMcpToolConfigs(self.mcpClient, info, permittedTools).cloneReadOnly();
        } on fail error e {
            return error ai:Error("Failed to initialize MCP toolkit", e);
        }
    }

    public isolated function getTools() returns ai:ToolConfig[] => self.tools;

    @ai:AgentTool
    public isolated function getusedleaves(mcp:CallToolParams params) returns mcp:CallToolResult|error {
        return self.mcpClient->callTool(params);
    }

    @ai:AgentTool
    public isolated function getemployemnthistory(mcp:CallToolParams params) returns mcp:CallToolResult|error {
        return self.mcpClient->callTool(params);
    }
}

final ai:ShortTermMemory aiShorttermmemoryResult = check new ();
