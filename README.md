<p align="center">
  <img src="https://raw.githubusercontent.com/Worth-Doing/brand-assets/main/png/variants/04-horizontal.png" alt="WorthDoing.ai" width="600" />
</p>

<h1 align="center">FlowBoard</h1>

<p align="center">
  <strong>The Legendary Native macOS Kanban &amp; Flow Map App</strong><br>
  Built with Swift + SwiftUI by <a href="https://worthdoing.ai">WorthDoing AI</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-macOS%2014%2B-blue?style=flat-square&logo=apple" alt="Platform" />
  <img src="https://img.shields.io/badge/Swift-6.0-orange?style=flat-square&logo=swift" alt="Swift" />
  <img src="https://img.shields.io/badge/SwiftUI-Native-purple?style=flat-square" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="License" />
  <img src="https://img.shields.io/badge/Notarized-Apple-black?style=flat-square&logo=apple" alt="Notarized" />
  <img src="https://img.shields.io/badge/Lines-6%2C286-lightgrey?style=flat-square" alt="Lines of Code" />
  <img src="https://img.shields.io/badge/Views-4%20Modes-teal?style=flat-square" alt="Views" />
  <img src="https://img.shields.io/badge/Files-24-yellow?style=flat-square" alt="Files" />
  <img src="https://img.shields.io/badge/No%20Electron-100%25%20Native-brightgreen?style=flat-square" alt="Native" />
  <img src="https://img.shields.io/badge/AI%20Free-No%20LLM-red?style=flat-square" alt="No AI" />
</p>

<p align="center">
  <a href="https://github.com/Worth-Doing/FlowBoard/releases/latest">
    <img src="https://img.shields.io/badge/Download-FlowBoard%20v1.0.0%20DMG-blue?style=for-the-badge&logo=apple" alt="Download DMG" />
  </a>
</p>

---

## What is FlowBoard?

FlowBoard is a **premium, native macOS kanban and flow visualization application** that feels like what Trello would be if it were designed as a first-class Mac product. It is built entirely in **Swift + SwiftUI** with zero web technologies, no Electron, no WebView, and no AI integrations.

FlowBoard offers **four distinct board views** — Kanban, Flow Map, Calendar, and Table — giving you complete flexibility in how you visualize and manage your projects. Every interaction is designed to feel immediate, elegant, and obvious.

> **This is not a clone. This is not a prototype. This is a legendary productivity tool.**

---

## Download & Install

### Direct Download

| Asset | Details |
|-------|---------|
| [**FlowBoard-1.0.0.dmg**](https://github.com/Worth-Doing/FlowBoard/releases/latest) | macOS 14+ · Apple Silicon & Intel · Signed & Notarized |

### Install from DMG

1. Download `FlowBoard-1.0.0.dmg` from the [latest release](https://github.com/Worth-Doing/FlowBoard/releases/latest)
2. Open the DMG
3. Drag **FlowBoard.app** into the **Applications** folder
4. Launch from Applications or Spotlight

> The app is **code-signed** with a Developer ID certificate and **notarized by Apple** — Gatekeeper will not block it.

### Build from Source

```bash
git clone https://github.com/Worth-Doing/FlowBoard.git
cd FlowBoard
swift build -c release
open .build/release/FlowBoard
```

Or build the full `.app` bundle:

```bash
chmod +x build.sh
./build.sh
open FlowBoard.app
```

---

## Features at a Glance

| Category | Features |
|----------|----------|
| ![Board](https://img.shields.io/badge/-Board%20Views-blue?style=flat-square) | Kanban · Flow Map · Calendar · Table |
| ![Cards](https://img.shields.io/badge/-Card%20Management-purple?style=flat-square) | Create · Edit · Archive · Delete · Drag & Drop · Inline Editing |
| ![Priority](https://img.shields.io/badge/-Priority%20System-orange?style=flat-square) | Critical · High · Medium · Low · None — with color-coded icons |
| ![Labels](https://img.shields.io/badge/-Labels%20&%20Tags-green?style=flat-square) | 8 colors · Custom names · Multi-assign · Filter by label |
| ![Deps](https://img.shields.io/badge/-Dependencies-teal?style=flat-square) | Card-to-card links · Visualized in Flow Map · Directed edges |
| ![Timer](https://img.shields.io/badge/-Focus%20Timer-red?style=flat-square) | 25-min Pomodoro · Pause/Resume · Time tracking per card |
| ![Search](https://img.shields.io/badge/-Search%20&%20Filter-yellow?style=flat-square) | Global search · Priority filter · Label filter · Due date filter |
| ![Export](https://img.shields.io/badge/-Export-grey?style=flat-square) | JSON · Markdown · CSV |
| ![Templates](https://img.shields.io/badge/-Templates-pink?style=flat-square) | 7 built-in templates · Instant board creation |
| ![Stats](https://img.shields.io/badge/-Statistics-indigo?style=flat-square) | Cards per list · Priority distribution · Completion rate · Due dates |

---

## The Four Board Views

### 1. Kanban View ![Kanban](https://img.shields.io/badge/-Default-blue?style=flat-square)

The classic board experience, elevated to feel truly native on macOS.

- **Horizontal scrolling columns** with smooth drag-and-drop
- **WIP (Work-In-Progress) limits** per column with red violation indicators
- **Collapsible columns** to focus on what matters
- **Inline editing** for card titles and list names (double-click to edit)
- **Card cover colors** (10 options) for instant visual categorization
- **Priority badges** displayed directly on each card
- **Due date badges** with smart formatting (Today, Tomorrow, overdue highlighting)
- **Checklist progress** shown as compact `3/5` indicators
- **Context menus** on every card and list for quick actions
- **Drag-and-drop** cards between lists with spring animation feedback

### 2. Flow Map View ![FlowMap](https://img.shields.io/badge/-Unique-purple?style=flat-square)

A **2D node-based canvas** that visualizes your cards as a connected dependency graph. This is FlowBoard's crown jewel feature.

- **Infinite canvas** with pan and zoom (trackpad + scroll)
- **Card nodes** color-coded by their parent list
- **Dependency edges** rendered as smooth Bezier curves with directional arrowheads
- **Draggable nodes** — reposition any card anywhere on the canvas
- **Auto-layout algorithm** that arranges nodes by list columns
- **Mini-map** in the bottom-left corner with viewport indicator
- **Zoom controls** (+/−/reset/auto-layout) in the bottom-right corner
- **List legend** showing color assignments for each column
- **Double-click** any node to open its card detail
- **Right-click** to add/remove dependency connections
- **Persistent positions** — node positions are saved and restored

### 3. Calendar View ![Calendar](https://img.shields.io/badge/-Timeline-green?style=flat-square)

A monthly calendar showing cards placed on their due dates.

- **Month navigation** with previous/next and "Today" button
- **Cards displayed on due dates** as compact pills
- **Priority color-coding** — critical cards appear with red indicators
- **Overdue highlighting** with distinct background
- **Click any card** to open its detail view
- **Up to 3 cards per day** displayed, with "+N more" overflow indicator
- **6-row calendar grid** with leading/trailing days from adjacent months

### 4. Table View ![Table](https://img.shields.io/badge/-Data-orange?style=flat-square)

A sortable spreadsheet-style view of all cards across the board.

- **7 visible columns**: Title, List, Priority, Due Date, Labels, Progress, Description context menu
- **5 sortable columns**: Title, List, Priority, Due Date, Checklist Progress
- **Ascending/descending sort** — click column headers to toggle
- **Alternating row backgrounds** for readability
- **Inline progress bars** for checklist completion
- **Priority icons** with color-coded text
- **Label chips** with color indicators
- **Smart date formatting** (Today, Tomorrow, Yesterday, or MMM d)
- **Click any row** to open the card detail

---

## Card System

### Card Properties

Every card in FlowBoard supports the following properties:

| Property | Description |
|----------|-------------|
| ![Title](https://img.shields.io/badge/-Title-333?style=flat-square) | Main card title, inline-editable |
| ![Description](https://img.shields.io/badge/-Description-333?style=flat-square) | Rich text description with multi-line editor |
| ![Priority](https://img.shields.io/badge/-Priority-orange?style=flat-square) | Critical / High / Medium / Low / None |
| ![Cover](https://img.shields.io/badge/-Cover%20Color-teal?style=flat-square) | 10 color options for visual categorization |
| ![Labels](https://img.shields.io/badge/-Labels-green?style=flat-square) | Multiple labels from the board's label set |
| ![Due Date](https://img.shields.io/badge/-Due%20Date-red?style=flat-square) | Optional due date with overdue/due-soon detection |
| ![Checklist](https://img.shields.io/badge/-Checklist-blue?style=flat-square) | Multiple items with completion tracking and progress bar |
| ![Dependencies](https://img.shields.io/badge/-Dependencies-purple?style=flat-square) | Links to other cards ("depends on") |
| ![Notes](https://img.shields.io/badge/-Notes-grey?style=flat-square) | Quick notes field for extra context |
| ![Time](https://img.shields.io/badge/-Time%20Tracked-yellow?style=flat-square) | Minutes spent via Focus Timer |

### Card Detail View

Opening a card reveals a spacious, premium detail editor with:

- Editable title (live-saving)
- Location badge showing which list the card belongs to
- Priority selector with visual buttons for all 5 levels
- Cover color picker with 10 color circles
- Labels section with toggle picker
- Due date picker (native macOS date picker)
- Full description editor (TextEditor)
- Dependencies section — add/remove card-to-card links
- Checklist with progress bar, add/toggle/delete items
- Notes field for quick annotations
- Time tracking display (from Focus Timer sessions)
- Archive/Delete via menu

---

## Priority System

FlowBoard includes a **5-level priority system** that permeates every view:

| Priority | Icon | Color | Sort Order |
|----------|------|-------|------------|
| ![Critical](https://img.shields.io/badge/-Critical-red?style=flat-square) | `exclamationmark.octagon.fill` | Red | 0 (highest) |
| ![High](https://img.shields.io/badge/-High-orange?style=flat-square) | `arrow.up.circle.fill` | Orange | 1 |
| ![Medium](https://img.shields.io/badge/-Medium-yellow?style=flat-square) | `minus.circle.fill` | Yellow | 2 |
| ![Low](https://img.shields.io/badge/-Low-blue?style=flat-square) | `arrow.down.circle.fill` | Blue | 3 |
| ![None](https://img.shields.io/badge/-None-grey?style=flat-square) | `circle` | Gray | 4 (lowest) |

Priorities are visible on:
- Card tiles in Kanban view
- Flow Map nodes
- Calendar day pills
- Table view rows
- Card detail view
- Filter panel

---

## WIP Limits

Each column can have an optional **Work-In-Progress limit**:

- Set via column context menu → "Set WIP Limit..."
- Displayed as a `3/5` badge on the column header
- When exceeded, the badge turns **red** and the column gets a **red border**
- Remove the limit anytime via "Remove WIP Limit"

---

## Dependencies & Flow Map

Cards can declare **dependencies** on other cards:

- Add dependencies from the Card Detail view → Dependencies section
- Select any other card in the board as a dependency
- Dependencies are **directed**: "Card A depends on Card B" means B → A
- In the **Flow Map view**, dependencies render as smooth **Bezier curves with arrowheads**
- Right-click a node to connect to another node or remove connections

---

## Focus Timer (Pomodoro)

FlowBoard includes a **built-in Pomodoro timer** for deep work sessions:

- **25-minute** default session
- Start from any card via right-click → "Start Focus Timer" or the card detail view
- **Floating widget** in the bottom-right corner (expandable/collapsible)
- **Circular progress ring** with real-time countdown
- **Pause / Resume / Stop / Restart** controls
- Plays a **system beep** on completion
- Automatically adds **25 minutes** to the card's time tracking
- Shows **total time tracked** in the card detail view

---

## Command Palette

Press **⌘K** to open the Command Palette — a Spotlight-style search for any action:

| Action | Description |
|--------|-------------|
| New Board | Create a new board |
| New Board from Template | Pick a template |
| Search | Open global search |
| Toggle Filters | Show/hide filter panel |
| Board Statistics | Open stats dashboard |
| Activity Log | View board activity |
| Switch to Flow Map | Change view mode |
| Switch to Calendar | Change view mode |
| Switch to Table | Change view mode |
| Switch to Board | Change view mode |
| Export as JSON | Save board as JSON |
| Export as Markdown | Save board as Markdown |
| Export as CSV | Save board as CSV |
| Auto-Layout Flow Map | Reset node positions |
| Go to [Board Name] | Navigate to any board |

- **Keyboard navigation** with ↑↓ arrows and Enter
- **Fuzzy search** by title and subtitle
- **Keyboard shortcut badges** displayed inline

---

## Search

Press **⌘F** to open global search:

- Searches across **all active boards**
- Matches **card titles**, **card descriptions**, and **board titles**
- **Instant results** as you type (case-insensitive)
- Results show **breadcrumb path**: Board → List → Card
- Click a result to **navigate directly** to the board and open the card
- Press **Escape** or click outside to dismiss

---

## Filter Panel

Press **⌘L** or click the filter icon to toggle the filter panel:

### Priority Filter
- Toggle any combination of Critical / High / Medium / Low
- Multi-select: show cards matching any selected priority

### Label Filter
- Toggle any of the board's labels
- Multi-select: show cards with any selected label

### Due Date Filter
- **Overdue Only** — show only past-due cards
- **Due Soon** — show cards due within 24 hours
- These are mutually exclusive

### Active Filter Indicator
- When filters are active, an orange **"Filtered"** badge appears in the toolbar
- Click it to **clear all filters** instantly

---

## Statistics Dashboard

Open with **⌘⇧I** or via the toolbar/command palette:

### Overview Grid (4 metrics)
| Metric | Description |
|--------|-------------|
| ![Cards](https://img.shields.io/badge/-Total%20Cards-blue?style=flat-square) | Total active cards across all lists |
| ![Lists](https://img.shields.io/badge/-Lists-purple?style=flat-square) | Number of active columns |
| ![Overdue](https://img.shields.io/badge/-Overdue-red?style=flat-square) | Cards past their due date |
| ![Completion](https://img.shields.io/badge/-Completion-green?style=flat-square) | Checklist completion percentage |

### Charts
- **Cards per List** — horizontal bar chart with list colors
- **Priority Distribution** — segmented color bar with legend
- **Due Date Overview** — breakdown by overdue / due soon / with date / no date
- **Recent Activity** — latest 8 activity entries with timestamps

---

## Activity Log

Every significant action on a board is automatically logged:

| Action | Tracked |
|--------|---------|
| `cardCreated` | Card created with title and list |
| `cardMoved` | Card moved between lists |
| `cardArchived` | Card archived |
| `cardDeleted` | Card deleted |
| `cardUpdated` | Card properties changed |
| `listCreated` | New list added |
| `listArchived` | List archived |
| `listDeleted` | List deleted |
| `priorityChanged` | Card priority updated |
| `dependencyAdded` | Dependency link created |
| `dependencyRemoved` | Dependency link removed |
| `dueDateSet` | Due date assigned |
| `checklistCompleted` | Checklist item completed |
| `labelAdded` | Label assigned to card |
| `labelRemoved` | Label removed from card |

- Maximum **200 entries** per board (oldest removed first)
- Each entry includes **timestamp**, **action icon**, **detail text**, **card title**, and **list title**
- Displayed with **relative timestamps** (e.g., "2m ago", "1h ago")

---

## Board Templates

FlowBoard ships with **7 pre-built templates** to get started instantly:

| Template | Color | Lists | Use Case |
|----------|-------|-------|----------|
| ![PM](https://img.shields.io/badge/-Project%20Management-blue?style=flat-square) | Blue | Backlog · To Do · In Progress · Review · Done | General task tracking |
| ![Sprint](https://img.shields.io/badge/-Software%20Sprint-purple?style=flat-square) | Purple | Sprint Backlog · In Dev · Code Review · QA · Done | Agile development |
| ![Content](https://img.shields.io/badge/-Content%20Calendar-orange?style=flat-square) | Orange | Ideas · Drafting · Editing · Ready · Published | Content creation |
| ![Roadmap](https://img.shields.io/badge/-Product%20Roadmap-teal?style=flat-square) | Teal | Now · Next · Later · Exploring | Product planning |
| ![Bugs](https://img.shields.io/badge/-Bug%20Tracking-red?style=flat-square) | Red | Reported · Confirmed · In Progress · Fixed · Verified | Issue management |
| ![Goals](https://img.shields.io/badge/-Personal%20Goals-green?style=flat-square) | Green | Goals · Working On · Completed · Reflections | Personal milestones |
| ![Empty](https://img.shields.io/badge/-Empty%20Board-grey?style=flat-square) | Gray | (none) | Start from scratch |

Each template includes **sample cards** to demonstrate intended usage.

---

## Export Formats

Export any board via the command palette, sidebar context menu, or toolbar:

### JSON Export
- Full board data with all nested structures
- ISO 8601 date encoding
- Pretty-printed with sorted keys
- Includes: cards, lists, labels, checklists, dependencies, positions, activities

### Markdown Export
```markdown
# Board Title

## List Name [3/5]

- **Card Title** [High]
  Description text here
  Due: Apr 15, 2026 (OVERDUE)
  - [x] Checklist item 1
  - [ ] Checklist item 2
```

### CSV Export
```csv
List,Title,Priority,Due Date,Labels,Checklist Progress,Description
"To Do","Build landing page","High","2026-04-15","Feature; Design","2/5","Main page redesign"
```

All exports use the native **macOS Save Panel** for file selection.

---

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `⌘N` | New Board |
| `⌘⇧N` | New Board from Template |
| `⌘F` | Global Search |
| `⌘K` | Command Palette |
| `⌘L` | Toggle Filter Panel |
| `⌘⇧I` | Board Statistics |
| `Escape` | Close modal / Cancel editing |
| `Return` | Confirm input / Submit |
| `↑` `↓` | Navigate Command Palette |
| `Double-click` | Edit text inline |

---

## Sidebar

The sidebar provides fast board navigation with:

### Quick Stats Bar
- Total boards count
- Total active cards count
- Overdue cards count (highlighted in red when > 0)

### Sections
- **Favorites** — boards marked with a star
- **Boards** — all active boards with color indicator, icon, title, and card count
- **Archived** — collapsible section for archived boards

### Board Context Menu (Right-click)
- Add/Remove from Favorites
- Duplicate Board
- View As → (Kanban / Flow Map / Calendar / Table)
- Statistics...
- Activity Log...
- Export → (JSON / Markdown / CSV)
- Archive
- Delete

---

## Design System

FlowBoard uses a consistent internal design system for visual harmony:

### Spacing Scale (4pt base)

| Token | Value | Usage |
|-------|-------|-------|
| `xxs` | 2pt | Tight gaps |
| `xs` | 4pt | Icon gaps |
| `sm` | 8pt | Inner padding |
| `md` | 12pt | Card padding |
| `lg` | 16pt | Section spacing |
| `xl` | 20pt | Board padding |
| `xxl` | 24pt | Modal padding |
| `xxxl` | 32pt | Large sections |
| `huge` | 48pt | Hero spacing |

### Corner Radius

| Token | Value | Usage |
|-------|-------|-------|
| `sm` | 4pt | Labels, small pills |
| `md` | 8pt | Cards |
| `lg` | 10pt | List containers |
| `xl` | 12pt | Modals |
| `xxl` | 16pt | Large cards |
| `pill` | 20pt | Capsule shapes |

### Animation Curves

| Curve | Duration | Usage |
|-------|----------|-------|
| `quick` | 0.15s ease | Hover states |
| `standard` | 0.25s ease | Transitions |
| `smooth` | Spring (0.35, 0.85) | Opening/closing |
| `drag` | Spring (0.3, 0.75) | Drag-and-drop |
| `bouncy` | Spring (0.4, 0.7) | Playful feedback |
| `slow` | 0.4s ease | Large reveals |

### View Modifiers

| Modifier | Description |
|----------|-------------|
| `.cardStyle()` | White background, rounded corners, subtle shadow |
| `.cardStyleElevated()` | Elevated card with stronger shadow |
| `.listContainerStyle()` | Light gray background with rounded corners |
| `.hoverable()` | Highlight on hover with animation |
| `.glassStyle()` | Frosted glass (vibrancy material + heavy shadow) |

---

## Data Model

### Board
```
Board
├── id: UUID
├── title: String
├── icon: String (SF Symbol)
├── color: BoardColor (9 options)
├── description: String?
├── isFavorite: Bool
├── isArchived: Bool
├── viewMode: BoardViewMode?
├── createdAt: Date
├── updatedAt: Date
├── labels: [CardLabel]
├── lists: [BoardList]
├── flowMapPositions: {cardId: NodePosition}
└── activities: [ActivityEntry]
```

### BoardList (Column)
```
BoardList
├── id: UUID
├── title: String
├── position: Int
├── isCollapsed: Bool
├── isArchived: Bool
├── wipLimit: Int?
├── color: LabelColor?
├── createdAt: Date
├── updatedAt: Date
└── cards: [Card]
```

### Card
```
Card
├── id: UUID
├── title: String
├── description: String
├── priority: CardPriority?
├── coverColor: CardCoverColor?
├── dueDate: Date?
├── labelIds: [UUID]
├── checklistItems: [ChecklistItem]
├── dependsOn: [UUID]?
├── notes: String?
├── timeSpentMinutes: Int?
├── position: Int
├── isArchived: Bool
├── createdAt: Date
└── updatedAt: Date
```

---

## Architecture

FlowBoard follows a clean **MVVM (Model-View-ViewModel)** architecture:

```
Sources/
├── FlowBoardApp.swift          # App entry point, window & menu config
├── Models.swift                 # All data models, enums, templates
├── AppState.swift               # Central ObservableObject (85+ methods)
├── PersistenceManager.swift     # JSON file persistence
├── DesignSystem.swift           # Design tokens & view modifiers
├── DragDropDelegates.swift      # Card & list drag-drop handlers
├── Components.swift             # 15+ reusable UI components
├── ContentView.swift            # Root NavigationSplitView
├── SidebarView.swift            # Board navigation sidebar
├── BoardView.swift              # Kanban board canvas
├── ListColumnView.swift         # Individual kanban column
├── CardTileView.swift           # Card preview component
├── CardDetailView.swift         # Card editor sheet
├── FlowMapView.swift            # Flow Map canvas & nodes
├── CalendarView.swift           # Calendar board view
├── TableView.swift              # Table board view
├── CommandPalette.swift         # ⌘K command search
├── SearchView.swift             # ⌘F global search
├── FilterPanel.swift            # Filter sidebar
├── StatisticsView.swift         # Board analytics
├── ActivityView.swift           # Activity log
├── FocusTimer.swift             # Pomodoro timer
├── NewBoardView.swift           # Board creation modal
└── TemplatePickerView.swift     # Template selection
```

### State Management
- **Single source of truth**: `AppState` (ObservableObject) with `@Published` properties
- **Auto-save**: 500ms debounce on any data change, writes to JSON
- **Persistence**: `~/Library/Application Support/FlowBoard/flowboard_data.json`
- **Date encoding**: ISO 8601 for timezone independence

### Key Architecture Decisions
- **No Xcode required** — built entirely with Swift Package Manager
- **No external dependencies** — zero third-party packages
- **No web technologies** — 100% native Swift + SwiftUI
- **No AI integration** — pure productivity tool
- **Backwards-compatible data model** — new fields are Optional for safe migration

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| ![Language](https://img.shields.io/badge/-Language-333?style=flat-square) | Swift 6.0 (language mode v5) |
| ![UI](https://img.shields.io/badge/-UI%20Framework-333?style=flat-square) | SwiftUI (NavigationSplitView, Canvas, Charts-ready) |
| ![Build](https://img.shields.io/badge/-Build%20System-333?style=flat-square) | Swift Package Manager |
| ![Persistence](https://img.shields.io/badge/-Persistence-333?style=flat-square) | JSON file (Codable, atomic writes) |
| ![Platform](https://img.shields.io/badge/-Platform-333?style=flat-square) | macOS 14.0+ (Sonoma and later) |
| ![Architecture](https://img.shields.io/badge/-Architecture-333?style=flat-square) | MVVM with ObservableObject |
| ![Signing](https://img.shields.io/badge/-Code%20Signing-333?style=flat-square) | Developer ID Application + Hardened Runtime |
| ![Notarization](https://img.shields.io/badge/-Notarization-333?style=flat-square) | Apple Notary Service (xcrun notarytool) |
| ![Distribution](https://img.shields.io/badge/-Distribution-333?style=flat-square) | DMG with stapled notarization ticket |

---

## System Requirements

| Requirement | Minimum |
|-------------|---------|
| **macOS** | 14.0 (Sonoma) or later |
| **Processor** | Apple Silicon or Intel |
| **Memory** | 4 GB RAM |
| **Disk** | 15 MB |
| **Display** | Retina recommended |

---

## File Structure

```
FlowBoard/
├── Package.swift                 # SPM manifest
├── build.sh                      # Basic build script
├── build_release.sh              # Full sign + DMG + notarize
├── entitlements.plist            # App entitlements
├── FlowBoard.app/                # Built app bundle
├── FlowBoard-1.0.0.dmg          # Distribution DMG
├── Assets/
│   ├── logo.svg                  # Source SVG logo
│   ├── FlowBoard.icns           # macOS icon (10 sizes)
│   ├── FlowBoard.iconset/       # Icon source PNGs
│   └── generate_icon.swift      # Icon generation script
└── Sources/                      # 24 Swift source files (6,286 lines)
```

---

## Building & Signing

### Debug Build
```bash
swift build
swift run
```

### Release Build (App Bundle)
```bash
./build.sh
open FlowBoard.app
```

### Full Distribution Build (Signed + Notarized DMG)
```bash
./build_release.sh
```

This script:
1. Builds a release binary with optimizations
2. Creates a proper `.app` bundle with Info.plist and icon
3. Code-signs with Developer ID + Hardened Runtime
4. Creates a DMG with Applications symlink
5. Signs the DMG
6. Submits to Apple for notarization
7. Staples the notarization ticket to the DMG

---

## Roadmap

Future versions may include:

- [ ] Cloud sync (iCloud / custom backend)
- [ ] Real-time collaboration
- [ ] AI-powered card suggestions
- [ ] Markdown editor for descriptions
- [ ] File attachments
- [ ] Card templates
- [ ] Recurring due dates
- [ ] Custom fields
- [ ] Board sharing & permissions
- [ ] iPad / iPhone companion app
- [ ] Undo / Redo system
- [ ] Swimlanes
- [ ] Board backgrounds & themes
- [ ] Import from Trello / Jira / Notion
- [ ] Webhook integrations

---

## License

MIT License — see [LICENSE](LICENSE) for details.

---

<p align="center">
  <br/>
  <strong>Built with precision by <a href="https://worthdoing.ai">WorthDoing AI</a></strong><br/>
  <sub>Crafting legendary native software for macOS</sub>
  <br/><br/>
  <img src="https://raw.githubusercontent.com/Worth-Doing/brand-assets/main/png/variants/04-horizontal.png" alt="WorthDoing.ai" width="300" />
</p>
