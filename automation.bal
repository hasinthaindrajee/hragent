import ballerina/ai;
import ballerina/log;

public function main() returns error? {
    do {
        ai:Document[]|ai:Document loadedDocs = check aiTextdataloader.load();

        ai:Document[] docList = loadedDocs is ai:Document[] ? loadedDocs : [loadedDocs];
        foreach ai:Document doc in docList {
            if doc is ai:TextDocument {
                log:printInfo("Document content", content = doc.content);
            }
        }
        check aiVectorknowledgebase.ingest(loadedDocs);

    } on fail error e {
        log:printError("Error occurred", 'error = e);
        return e;
    }
}
