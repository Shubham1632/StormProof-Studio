

export interface paths {
    "/check": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        
        post: operations["check_topology_check_post"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
}
export type webhooks = Record<string, never>;
export interface components {
    schemas: {
        
        BoltSpec: {
            
            id: string;
            
            processing_time_ms: number;
            
            threads: number;
            
            queue_capacity: number;
        };
        
        CheckResponse: {
            
            ok: boolean;
            
            lean_source: string;
            
            output: string;
        };
        
        EdgeSpec: {
            
            id: string;
            
            source: string;
            
            target: string;
            
            routing: "choice" | "broadcast";
        };
        
        HTTPValidationError: {
            
            detail?: components["schemas"]["ValidationError"][];
        };
        
        SpoutSpec: {
            
            id: string;
            
            interval_ms: number;
        };
        
        TopologyDocument: {
            
            spouts: components["schemas"]["SpoutSpec"][];
            
            bolts: components["schemas"]["BoltSpec"][];
            
            edges: components["schemas"]["EdgeSpec"][];
        };
        
        ValidationError: {
            
            loc: (string | number)[];
            
            msg: string;
            
            type: string;
            
            input?: unknown;
            
            ctx?: Record<string, never>;
        };
    };
    responses: never;
    parameters: never;
    requestBodies: never;
    headers: never;
    pathItems: never;
}
export type $defs = Record<string, never>;
export interface operations {
    check_topology_check_post: {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["TopologyDocument"];
            };
        };
        responses: {
            
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["CheckResponse"];
                };
            };
            
            422: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["HTTPValidationError"];
                };
            };
        };
    };
}
