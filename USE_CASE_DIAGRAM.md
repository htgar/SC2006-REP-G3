```mermaid
graph TB
    %% Actors
    User["👤 Elderly User<br/>(Primary Actor)"]
    EmergencyContact["👥 Emergency Contact<br/>(Secondary Actor)"]
    
    %% External Systems
    DataGovSG[("🗄️ data.gov.sg<br/>(Location Database)")]
    LTAAPI[("🚌 LTA DataMall API<br/>(Real-time Transport)")]
    SpeechAPI[("🔊 Speech Synthesis API<br/>(Voice Output)")]
    LLM[("🤖 LLM/Chatbot Service<br/>(NLP)")]
    
    %% Main Use Cases
    UC1["UC1: Search for<br/>Destination<br/>(REQ-2.1)"]
    UC2["UC2: Navigate Using<br/>Landmarks<br/>(REQ-2.2)"]
    UC3["UC3: Plan Accessible<br/>Route<br/>(REQ-4)"]
    UC4["UC4: Conversational<br/>Interaction<br/>(REQ-5)"]
    
    %% Supporting Use Cases
    UC5["UC5: Request<br/>Emergency Help"]
    UC6["UC6: Share Location<br/>with Family"]
    UC7["UC7: Receive Voice<br/>Instructions"]
    UC8["UC8: Handle Route<br/>Deviation"]
    
    %% User to Main Use Cases
    User -->|uses| UC1
    User -->|uses| UC2
    User -->|uses| UC3
    User -->|uses| UC4
    User -->|initiates| UC5
    User -->|enables| UC6
    
    %% Use Case Relationships - Include
    UC1 -.->|<<include>>| UC4
    UC2 -.->|<<include>>| UC7
    UC3 -.->|<<include>>| UC1
    UC3 -.->|<<include>>| UC2
    UC3 -.->|<<include>>| UC4
    UC3 -.->|<<include>>| UC7
    
    %% Use Case Relationships - Extend
    UC8 -.->|<<extend>>| UC2
    UC8 -.->|<<extend>>| UC3
    
    %% External System Connections
    UC1 -->|queries| DataGovSG
    UC3 -->|queries| DataGovSG
    UC3 -->|queries| LTAAPI
    UC4 -->|processes with| LLM
    UC7 -->|uses| SpeechAPI
    
    %% Emergency Contact Connection
    UC5 -->|notifies| EmergencyContact
    UC6 -->|shares with| EmergencyContact
    
    %% Styling
    classDef actor fill:#e1f5ff,stroke:#01579b,stroke-width:2px
    classDef usecase fill:#fff9c4,stroke:#f57f17,stroke-width:2px
    classDef system fill:#f3e5f5,stroke:#4a148c,stroke-width:2px
    classDef support fill:#e8f5e9,stroke:#1b5e20,stroke-width:2px
    
    class User,EmergencyContact actor
    class UC1,UC2,UC3,UC4 usecase
    class DataGovSG,LTAAPI,SpeechAPI,LLM system
    class UC5,UC6,UC7,UC8 support
```

**Alternative Detailed Version with All Features:**

```mermaid
graph TB
    %% === ACTORS ===
    subgraph Actors
        User["👤 Elderly User"]
        Emergency["👥 Emergency Contact"]
    end
    
    %% === MAIN USE CASES ===
    subgraph "Core Navigation Features"
        UC1["UC1: Search for Destination<br/>Using Conversational Input<br/>───────────<br/>• Text or voice input<br/>• Singapore locations<br/>• Colloquial descriptions<br/>(REQ-2.1, REQ-5)"]
        
        UC2["UC2: Navigate Using<br/>Landmark-Based Directions<br/>───────────<br/>• Coffee shops, bus stops<br/>• Towards language<br/>• Minimize street names<br/>(REQ-2.2)"]
        
        UC3["UC3: Plan Accessible Route<br/>with Public Transport<br/>───────────<br/>• Covered walkways<br/>• Avoid stairs<br/>• Auto transport mode<br/>(REQ-4)"]
        
        UC4["UC4: Conversational AI<br/>Interaction<br/>───────────<br/>• Intent recognition<br/>• Context maintenance<br/>• Multi-turn dialogue<br/>(REQ-5)"]
    end
    
    %% === SUPPORTING USE CASES ===
    subgraph "Supporting Features"
        UC5["UC5: Emergency<br/>Assistance<br/>───────<br/>• One-tap call<br/>• Location SMS"]
        
        UC6["UC6: Location<br/>Sharing<br/>───────<br/>• Live tracking<br/>• Family link"]
        
        UC7["UC7: Voice<br/>Navigation<br/>───────<br/>• Text-to-speech<br/>• Multi-language"]
        
        UC8["UC8: Route<br/>Recalculation<br/>───────<br/>• Deviation detection<br/>• 5-sec update"]
        
        UC9["UC9: Offline<br/>Navigation<br/>───────<br/>• Cached maps<br/>• Basic routing"]
        
        UC10["UC10: Real-time<br/>Transport Info<br/>───────<br/>• Bus arrivals<br/>• MRT alerts"]
    end
    
    %% === EXTERNAL SYSTEMS ===
    subgraph "External Systems"
        DataGov[("🗄️ data.gov.sg<br/>───────<br/>HDB blocks<br/>Hawker centers<br/>MRT stations")]
        
        LTA[("🚌 LTA DataMall<br/>───────<br/>Bus arrivals<br/>MRT status<br/>Disruptions")]
        
        Speech[("🔊 Speech<br/>Synthesis API<br/>───────<br/>EN, ZH voices")]
        
        ChatBot[("🤖 LLM/Chatbot<br/>───────<br/>NLP service<br/>Intent recognition")]
    end
    
    %% === USER INTERACTIONS ===
    User -->|"1. Searches location"| UC1
    User -->|"2. Follows directions"| UC2
    User -->|"3. Starts navigation"| UC3
    User -->|"4. Interacts naturally"| UC4
    User -->|"SOS: Emergency"| UC5
    User -->|"Safety: Track me"| UC6
    
    %% === INCLUDE RELATIONSHIPS ===
    UC1 -.->|"<<include>>"| UC4
    UC2 -.->|"<<include>>"| UC7
    UC3 -.->|"<<include>>"| UC1
    UC3 -.->|"<<include>>"| UC2
    UC3 -.->|"<<include>>"| UC4
    UC3 -.->|"<<include>>"| UC7
    UC3 -.->|"<<include>>"| UC10
    
    %% === EXTEND RELATIONSHIPS ===
    UC8 -.->|"<<extend>><br/>[deviation detected]"| UC2
    UC8 -.->|"<<extend>><br/>[off route]"| UC3
    UC9 -.->|"<<extend>><br/>[no internet]"| UC3
    
    %% === SYSTEM CONNECTIONS ===
    UC1 -->|"Query locations"| DataGov
    UC3 -->|"Get route data"| DataGov
    UC4 -->|"Process language"| ChatBot
    UC7 -->|"Generate speech"| Speech
    UC10 -->|"Get real-time data"| LTA
    
    %% === EMERGENCY CONNECTIONS ===
    UC5 -->|"Call & SMS"| Emergency
    UC6 -->|"Share location"| Emergency
    
    %% === STYLING ===
    classDef actorStyle fill:#e1f5ff,stroke:#01579b,stroke-width:3px,color:#000
    classDef mainUC fill:#fff9c4,stroke:#f57f17,stroke-width:2px,color:#000
    classDef supportUC fill:#e8f5e9,stroke:#1b5e20,stroke-width:2px,color:#000
    classDef systemStyle fill:#f3e5f5,stroke:#4a148c,stroke-width:2px,color:#000
    
    class User,Emergency actorStyle
    class UC1,UC2,UC3,UC4 mainUC
    class UC5,UC6,UC7,UC8,UC9,UC10 supportUC
    class DataGov,LTA,Speech,ChatBot systemStyle
```

**Simplified Version (Clean and Professional):**

```mermaid
%%{init: {'theme':'base', 'themeVariables': { 'primaryColor':'#fff9c4','primaryTextColor':'#000','primaryBorderColor':'#f57f17','lineColor':'#666','secondaryColor':'#e1f5ff','tertiaryColor':'#f3e5f5'}}}%%

flowchart TB
    %% Actors
    User([Elderly User])
    
    %% Main System Boundary
    subgraph System["Navigation App System"]
        direction TB
        
        %% Core Use Cases
        UC1[Search for Destination<br/><i>REQ-2.1</i>]
        UC2[Navigate Using Landmarks<br/><i>REQ-2.2</i>]
        UC3[Plan Accessible Route<br/><i>REQ-4</i>]
        UC4[Conversational Interaction<br/><i>REQ-5</i>]
        
        %% Supporting
        UC5[Emergency Assistance]
        UC6[Voice Navigation]
    end
    
    %% External Systems
    DB[(data.gov.sg)]
    LTA[(LTA DataMall)]
    Speech[(Speech API)]
    LLM[(Chatbot/LLM)]
    
    %% Connections
    User -->|uses| UC1
    User -->|uses| UC2
    User -->|uses| UC3
    User -->|uses| UC4
    User -->|initiates| UC5
    
    UC1 -.include.-> UC4
    UC3 -.include.-> UC1
    UC3 -.include.-> UC2
    UC3 -.include.-> UC6
    UC2 -.include.-> UC6
    
    UC1 --> DB
    UC3 --> DB
    UC3 --> LTA
    UC4 --> LLM
    UC6 --> Speech
    
    %% Styling
    classDef actor fill:#e1f5ff,stroke:#01579b,stroke-width:2px
    classDef usecase fill:#fff9c4,stroke:#f57f17,stroke-width:2px
    classDef external fill:#f3e5f5,stroke:#4a148c,stroke-width:2px
    
    class User actor
    class UC1,UC2,UC3,UC4,UC5,UC6 usecase
    class DB,LTA,Speech,LLM external
```
