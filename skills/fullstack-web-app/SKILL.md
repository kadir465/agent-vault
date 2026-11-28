---
name: fullstack-web-app
description: Use when building, modifying, or reviewing TypeScript, React, Next.js, or Vite frontend applications, API client layers, state management, forms, and UI components.
---

# Full-Stack Web & React TypeScript Standard

## Objective
Enforce strict TypeScript safety, runtime API contract validation, clean separation between UI components and data fetching, disciplined state hierarchy, and complete 4-state UI resilience aligned with `ARCHITECTURE.md`, `CONVENTIONS.md`, and `SECURITY.md`.

---

## 1. Strict TypeScript & Runtime Contract Validation
- **Zero `any` Policy:** Never use `any`, `@ts-ignore`, or unguarded type assertions (`res.json() as MyType`) on external network payloads. Narrow unknown inputs with Zod schemas or explicit type guards.
- **Boundary Contract Enforcement:** Every API client function must validate incoming responses against a Zod schema matching the backend Pydantic/OpenAPI contract and unwrap the standard response envelope (`CONVENTIONS.md`):
  - Check `envelope.success === true` before accessing `envelope.data`.
  - Map `envelope.error` (`code`, `message`, `details`) into a typed `ApiClientError` instance for UI error handling.
- **Single Source of Truth for Types:** Infer TypeScript types directly from Zod schemas (`z.infer<typeof UserSchema>`) rather than maintaining duplicate manual interfaces that drift from runtime validation.

---

## 2. Component Architecture & Layering
Enforce the presentation boundary rules from `ARCHITECTURE.md`:
1. **API Clients (`services/api/` or `lib/api/`):**
   - Centralize `fetch` wrappers, base URL resolution, auth header injection, request timeouts (`AbortSignal.timeout`), and Zod response parsing in dedicated client modules.
   - Components must **never** call raw `fetch()`, `axios`, or database SDKs directly inside JSX files.
2. **Domain Hooks (`hooks/`):**
   - Encapsulate server cache queries, mutations, and multi-step form workflows inside custom hooks (`useDocumentAnalysis`, `useUpdateProfile`).
3. **Presentational & Container Components (`components/`, `pages/`):**
   - Keep components focused and under **250–300 lines**. Extract reusable sub-components when a file mixes layout orchestration with complex interactive widgets.
   - Define explicit `interface ComponentNameProps` contracts; avoid `React.FC` implicit children patterns.

---

## 3. State Management Hierarchy
Place state at the lowest, most specialized tier that satisfies the requirement. Never duplicate server state into global client stores:
1. **URL State (Search Params / Route Params):** Filters, pagination, active tabs, search queries, and shareable view modes belong in the URL.
2. **Server Cache State (TanStack Query / SWR):** All remote API data, loading flags, caching, background refetching, and cache invalidation belong in a dedicated server-state library.
3. **Local Component State (`useState` / `useReducer`):** Ephemeral UI interactions (modal open/close, hover state, controlled input drafts) stay local to the component.
4. **Global Client State (Zustand / React Context):** Reserved strictly for cross-tree client-only concerns (theme, sidebar collapse, active toast queue, session metadata).

---

## 4. React Hooks & Rendering Discipline
- **No `useEffect` for Derived State:** Never compute values from props or existing state inside `useEffect` + `setState`. Compute derived values directly during render (or wrap expensive computations in `useMemo` only when profiled).
- **No Raw `fetch` in `useEffect`:** Never write manual `useEffect(() => { fetch(...) }, [])` data-fetching loops that lack deduplication, caching, retry logic, and race-condition cancellation.
- **Event-Driven Side Effects:** Trigger mutations and analytics events inside user event handlers (`onClick`, `onSubmit`), not via reactive `useEffect` watchers.
- **Stable List Keys:** Never use array indices (`index`) as React `key` props on dynamic, sortable, or filterable lists; use stable entity IDs.

---

## 5. Mandatory 4-State UI Matrix & Mutation Resilience
Every data-driven view or widget must explicitly handle all four asynchronous states—never ship happy-path-only rendering:
1. **Loading State:** Render layout-preserving skeleton placeholders or accessible loading indicators (`aria-busy="true"`).
2. **Empty State:** Render an intentional zero-data message explaining why nothing is shown and providing a clear next action (e.g., "Create first item" or "Clear filters").
3. **Error State:** Render a user-safe error banner/card displaying a clear message and an explicit **Retry** action button (`refetch()`), wrapped by a route-level Error Boundary.
4. **Success State:** Render the validated domain data cleanly.
- **Form & Mutation Guardrails:**
  - Validate form inputs on the client with the same Zod schema used by the API boundary before submitting.
  - Disable submit buttons while `isPending` is true to prevent duplicate requests, and invalidate affected server cache queries immediately on mutation success.

---

## 6. Accessibility & Frontend Security Baseline
- **Semantic HTML & Keyboard Access:** Use native `<button>`, `<a href>`, `<label htmlFor>`, and `<form>` elements rather than clickable `<div>` tags. Provide `aria-label` on all icon-only interactive controls.
- **XSS Prevention:** Never use `dangerouslySetInnerHTML` unless sanitized through a strict allowlist sanitizer (e.g., DOMPurify).
- **Client Bundle Secret Hygiene:** Never reference server-only secrets in `VITE_*` or `NEXT_PUBLIC_*` environment variables, as all public env vars are bundled into client JavaScript.

---

## Anti-Patterns: Rejected vs. Accepted Implementation

### Rejected (Raw Fetch in `useEffect` + `any` + Derived State Effect + Missing States)
```tsx
export function ProjectList() {
  const [projects, setProjects] = useState<any[]>([]);
  const [count, setCount] = useState(0);

  useEffect(() => {
    fetch("/api/projects").then((r) => r.json()).then(setProjects); // Unvalidated any, no error/loading state
  }, []);

  useEffect(() => {
    setCount(projects.length); // Unnecessary derived state effect
  }, [projects]);

  return <ul>{projects.map((p, i) => <li key={i}>{p.name}</li>)}</ul>;
}
```

### Accepted (Zod Contract + Server Cache Hook + Derived Render + 4-State UI)
```tsx
const ProjectSchema = z.object({
  id: z.string().uuid(),
  name: z.string().min(1),
});
type Project = z.infer<typeof ProjectSchema>;

export function ProjectList() {
  const { data: projects, isLoading, isError, refetch } = useProjectsQuery();

  if (isLoading) return <ProjectListSkeleton />;
  if (isError) return <ErrorState message="Failed to load projects." onRetry={refetch} />;
  if (!projects || projects.length === 0) return <EmptyState title="No projects yet" />;

  const projectCount = projects.length; // Computed directly during render

  return (
    <section aria-label={`Projects (${projectCount})`}>
      <ul>
        {projects.map((project: Project) => (
          <li key={project.id}>{project.name}</li>
        ))}
      </ul>
    </section>
  );
}
```

```