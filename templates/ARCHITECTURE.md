# System Architecture & Layer Boundaries

## 1. High-Level Overview
{{SYSTEM_ARCHITECTURE_SUMMARY}}

## 2. Layered Dependency Flow
Dependencies must point strictly inward toward the **Domain** layer. Outer layers may depend on inner layers; inner layers must never import from outer layers.

```mermaid
graph TD
    Presentation[Presentation / API Routers / UI] --> Application[Application / Use Cases / Services]
    Application --> Domain[Domain / Entities / Core Logic]
    Infrastructure[Infrastructure / DB / External APIs / LLMs] --> Domain
    Application -.->|Interfaces / Ports| Infrastructure
```

## 3. Strict Import Matrix

| Source Layer | Allowed Imports | Forbidden Imports |
| :--- | :--- | :--- |
| **Presentation** (`api/`, `routes/`, `ui/`) | `Application`, `Domain` (DTOs/Types) | `Infrastructure` (Direct DB queries, raw HTTP clients) |
| **Application** (`services/`, `use_cases/`) | `Domain`, `Infrastructure` (via interfaces/repositories) | `Presentation` (HTTP request/response objects, UI state) |
| **Domain** (`domain/`, `models/`, `core/`) | Standard library, pure validation primitives | `Presentation`, `Application`, `Infrastructure`, Framework SDKs |
| **Infrastructure** (`db/`, `adapters/`, `clients/`) | `Domain`, external SDKs | `Presentation`, `Application` |

## 4. Directory Map
```text
{{DIRECTORY_STRUCTURE}}
```

## 5. Protected Zones & Architectural Smell Thresholds
- **Protected Directories:** `{{PROTECTED_PATHS}}` (Do not modify without explicit approval).
- **Thin Routers / Thin Components:** HTTP route handlers and React UI components must contain zero business logic; delegate immediately to services or hooks.
- **File & Function Size Limits:** Flag and decompose files exceeding **300 lines** or functions exceeding **40 lines** of logic.
- **Zero Circular Dependencies:** Module A importing Module B while Module B imports Module A is strictly forbidden. Extract shared types into `Domain`.
