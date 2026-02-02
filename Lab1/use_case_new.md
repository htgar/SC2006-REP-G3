---
config:
  layout: fixed
---
flowchart LR
 subgraph System[" "]
    direction TB
        UC01["Recognise<br>Locations"]
        UC02["Provide Landmark<br>Directions"]
        UC03["Intelligent Route<br>Planning &amp; Navigation"]
        UC04["Process<br>Voice Input"]
        UC05["Conversational<br>AI Chatbot"]
        UC06["Switch<br>Language"]
  end
    User["👤<br>User<br>(Elderly<br>Commuter)"] --> UC01 & UC02 & UC03 & UC04 & UC05 & UC06
    UC03 -. &lt;include&gt; .-> UC01
    UC04 -. &lt;include&gt; .-> UC01
    UC05 -. &lt;include&gt; .-> UC01 & UC04 & UC03
    UC01 --> LocationSvc["Location<br>Service"] & DataGov["data.gov.sg<br>Database"]
    UC02 --> LocationSvc
    UC03 --> LocationSvc & RoutingSvc["Routing<br>Service"] & WeatherSvc["Weather<br>Service"] & TTSEngine["Text-to-<br>Speech Engine"]
    UC04 --> DeviceVoice["Device Voice<br>Dictation"]
    UC05 --> ConvAI["Conversational<br>AI Service"]

    style UC01 fill:#fff9c4,stroke:#000,stroke-width:2px
    style UC02 fill:#fff9c4,stroke:#000,stroke-width:2px
    style UC03 fill:#fff9c4,stroke:#000,stroke-width:2px
    style UC04 fill:#fff9c4,stroke:#000,stroke-width:2px
    style UC05 fill:#fff9c4,stroke:#000,stroke-width:2px
    style UC06 fill:#fff9c4,stroke:#000,stroke-width:2px
    style User fill:#e1f5ff,stroke:#000,stroke-width:3px
    style LocationSvc fill:#f3e5f5,stroke:#000,stroke-width:2px
    style DataGov fill:#f3e5f5,stroke:#000,stroke-width:2px
    style RoutingSvc fill:#f3e5f5,stroke:#000,stroke-width:2px
    style WeatherSvc fill:#f3e5f5,stroke:#000,stroke-width:2px
    style TTSEngine fill:#f3e5f5,stroke:#000,stroke-width:2px
    style DeviceVoice fill:#f3e5f5,stroke:#000,stroke-width:2px
    style ConvAI fill:#f3e5f5,stroke:#000,stroke-width:2px
