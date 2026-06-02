#!/usr/bin/env bash

# Lyte Workers — Field Installer
# https://github.com/Lyte-Works/lyte-workers
#
# Usage:
#   curl -s https://raw.githubusercontent.com/Lyte-Works/lyte-workers/main/install.sh | bash
#   curl -s https://raw.githubusercontent.com/Lyte-Works/lyte-workers/main/install.sh | bash -s -- --workers=frontend-developer,backend-developer
#   curl -s https://raw.githubusercontent.com/Lyte-Works/lyte-workers/main/install.sh | bash -s -- --software-engineering
#   curl -s https://raw.githubusercontent.com/Lyte-Works/lyte-workers/main/install.sh | bash -s -- --all

set +e  # We handle errors explicitly

REPO="Lyte-Works/lyte-workers"
BRANCH="main"
BASE_URL="https://raw.githubusercontent.com/$REPO/$BRANCH"

# Primordial workers (always installed)
PRIMORDIALS="guide architect keeper"

# Spectra and their workers
SOFTWARE_ENGINEERING="frontend-developer backend-developer ui-designer code-reviewer security-analyst devops-engineer"
STRATEGY="business-strategist research-analyst product-manager"
COMMUNICATIONS="marketing-strategist content-writer performance-marketer brand-designer pr-manager"
OPERATIONS="sales-lead financial-analyst people-manager legal-advisor"
ALL_WORKERS="$SOFTWARE_ENGINEERING $STRATEGY $COMMUNICATIONS $OPERATIONS"

# Worker to spectrum mapping
worker_spectrum() {
    local worker="$1"
    case "$worker" in
        frontend-developer|backend-developer|ui-designer|code-reviewer|security-analyst|devops-engineer) echo "software-engineering" ;;
        business-strategist|research-analyst|product-manager) echo "strategy" ;;
        marketing-strategist|content-writer|performance-marketer|brand-designer|pr-manager) echo "communications" ;;
        sales-lead|financial-analyst|people-manager|legal-advisor) echo "operations" ;;
        *) echo "" ;;
    esac
}

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# Parse arguments
SELECTED_WORKERS=""
for arg in "$@"; do
    case "$arg" in
        --all)
            SELECTED_WORKERS="$ALL_WORKERS"
            ;;
        --software-engineering)
            SELECTED_WORKERS="$SOFTWARE_ENGINEERING"
            ;;
        --strategy)
            SELECTED_WORKERS="$STRATEGY"
            ;;
        --communications)
            SELECTED_WORKERS="$COMMUNICATIONS"
            ;;
        --operations)
            SELECTED_WORKERS="$OPERATIONS"
            ;;
        --workers=*)
            SELECTED_WORKERS=$(echo "${arg#--workers=}" | tr ',' ' ')
            ;;
        --help|-h)
            echo "Usage: install.sh [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --all                    Install all workers (the full team)"
            echo "  --software-engineering   Frontend Developer, Backend Developer, UI Designer,"
            echo "                           Code Reviewer, Security Analyst, DevOps Engineer"
            echo "  --strategy               Business Strategist, Research Analyst, Product Manager"
            echo "  --communications         Marketing Strategist, Content Writer, Performance Marketer,"
            echo "                           Brand Designer, PR Manager"
            echo "  --operations             Sales Lead, Financial Analyst, People Manager, Legal Advisor"
            echo "  --workers=LIST           Install specific workers (comma-separated)"
            echo "                           e.g., --workers=frontend-developer,backend-developer"
            echo ""
            echo "Primordial workers (Guide, Architect, Keeper)"
            echo "are always installed."
            echo ""
            echo "No arguments: interactive selection"
            exit 0
            ;;
    esac
done

# ─────────────────────────────────────────────
# In the beginning...
# ─────────────────────────────────────────────

echo ""
echo -e "${CYAN}In the beginning...${NC}"
echo ""

# Interactive selection if no arguments
if [ -z "$SELECTED_WORKERS" ]; then
    echo "Which workers do you need?"
    echo ""
    echo -e "  ${GREEN}1)${NC} All workers — the full team (21)"
    echo -e "  ${GREEN}2)${NC} Software Engineering (6) — frontend, backend, design, review, security, devops"
    echo -e "  ${GREEN}3)${NC} Strategy (3) — business strategy, research, product management"
    echo -e "  ${GREEN}4)${NC} Communications (5) — marketing, content, ads, brand, PR"
    echo -e "  ${GREEN}5)${NC} Operations (4) — sales, finance, people, legal"
    echo -e "  ${GREEN}6)${NC} Pick specific workers"
    echo ""
    echo -e "  ${CYAN}Primordial workers are always included.${NC}"
    echo ""
    read -p "Choose [1-6]: " choice

    case "$choice" in
        1) SELECTED_WORKERS="$ALL_WORKERS" ;;
        2) SELECTED_WORKERS="$SOFTWARE_ENGINEERING" ;;
        3) SELECTED_WORKERS="$STRATEGY" ;;
        4) SELECTED_WORKERS="$COMMUNICATIONS" ;;
        5) SELECTED_WORKERS="$OPERATIONS" ;;
        6)
            echo ""
            echo "Available workers:"
            echo ""
            echo "  Software Engineering:  frontend-developer, backend-developer, ui-designer,"
            echo "                         code-reviewer, security-analyst, devops-engineer"
            echo "  Strategy:              business-strategist, research-analyst, product-manager"
            echo "  Communications:        marketing-strategist, content-writer, performance-marketer,"
            echo "                         brand-designer, pr-manager"
            echo "  Operations:            sales-lead, financial-analyst, people-manager, legal-advisor"
            echo ""
            read -p "Enter worker names (comma-separated): " worker_input
            SELECTED_WORKERS=$(echo "$worker_input" | tr ',' ' ')
            ;;
        *)
            echo "Invalid choice. Run again."
            exit 1
            ;;
    esac
fi

# ─────────────────────────────────────────────
# Create directories
# ─────────────────────────────────────────────

mkdir -p workers/primordials workers/prima workers/mechanica

# ─────────────────────────────────────────────
# Download field files
# ─────────────────────────────────────────────

echo -e "${BLUE}Downloading field files...${NC}"

# Root-level files: config + entry points + universal framework files
for file in alignment.md router.md CLAUDE.md boot-sequence.md lookup-routes.md lyte.md patterns.md stack.md; do
    curl -sf "$BASE_URL/workers/$file" -o "workers/$file" 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} $file" || \
        echo -e "  ${YELLOW}✗${NC} $file — download failed"
done

# Prima manifestation (Architect — structure) + its sub-guides
for file in prima.md data-guide.md; do
    curl -sf "$BASE_URL/workers/prima/$file" -o "workers/prima/$file" 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} prima/$file" || \
        echo -e "  ${YELLOW}✗${NC} prima/$file — download failed"
done

# Mechanica manifestation (Keeper — flow) + its sub-guides
for file in mechanica.md coding-guide.md design-guide.md; do
    curl -sf "$BASE_URL/workers/mechanica/$file" -o "workers/mechanica/$file" 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} mechanica/$file" || \
        echo -e "  ${YELLOW}✗${NC} mechanica/$file — download failed"
done

# ─────────────────────────────────────────────
# Install Primordials (always)
# ─────────────────────────────────────────────

echo -e "${BLUE}Installing primordial workers...${NC}"
PRIMORDIAL_COUNT=0
for worker in $PRIMORDIALS; do
    curl -sf "$BASE_URL/workers/primordials/$worker.md" -o "workers/primordials/$worker.md" 2>/dev/null
    if [ -s "workers/primordials/$worker.md" ]; then
        PRIMORDIAL_COUNT=$((PRIMORDIAL_COUNT + 1))
        echo -e "  ${GREEN}✓${NC} $worker"
    else
        echo -e "  ${YELLOW}✗${NC} $worker — download failed"
    fi
done

# ─────────────────────────────────────────────
# Install selected workers
# ─────────────────────────────────────────────

echo -e "${BLUE}Installing workers...${NC}"

SPECTRA_DONE=""
WORKER_COUNT=0
for worker in $SELECTED_WORKERS; do
    spectrum=$(worker_spectrum "$worker")

    if [ -z "$spectrum" ]; then
        echo -e "  ${YELLOW}✗${NC} $worker — unknown worker name, skipping"
        continue
    fi

    # Create spectrum directory and download spectrum alignment if not done yet
    if ! echo "$SPECTRA_DONE" | grep -q "$spectrum"; then
        mkdir -p "workers/$spectrum"
        curl -sf "$BASE_URL/workers/$spectrum/alignment.md" -o "workers/$spectrum/alignment.md" 2>/dev/null || true
        SPECTRA_DONE="$SPECTRA_DONE $spectrum"
    fi

    # Download worker file
    curl -sf "$BASE_URL/workers/$spectrum/$worker.md" -o "workers/$spectrum/$worker.md" 2>/dev/null

    if [ -s "workers/$spectrum/$worker.md" ]; then
        WORKER_COUNT=$((WORKER_COUNT + 1))
        echo -e "  ${GREEN}✓${NC} $worker"
    else
        echo -e "  ${YELLOW}✗${NC} $worker — download failed"
        rm -f "workers/$spectrum/$worker.md"
    fi
done

# ─────────────────────────────────────────────
# Create AI bridge files
# ─────────────────────────────────────────────

if [ ! -f "CLAUDE.md" ]; then
    echo -e "${BLUE}Creating AI bridge files...${NC}"
    cat > CLAUDE.md << 'CLAUDEEOF'
# This project uses Lyte Workers

Read `workers/router.md` and follow it. You are the Observer.

When dispatching workers, spawn each worker as a subagent. Build the boot prompt from the router's boot sequence — field alignment, worker file, field memory, and any relevant lessons.

---

This project uses [Lyte Workers](https://github.com/Lyte-Works/lyte-workers) by [Lyte Works](https://lyte.works).
CLAUDEEOF
    echo -e "  ${GREEN}✓${NC} CLAUDE.md"

    # Create .cursorrules (same content for Cursor)
    cp CLAUDE.md .cursorrules 2>/dev/null && echo -e "  ${GREEN}✓${NC} .cursorrules" || true

    # Create .windsurfrules (same content for Windsurf)
    cp CLAUDE.md .windsurfrules 2>/dev/null && echo -e "  ${GREEN}✓${NC} .windsurfrules" || true
else
    echo -e "  ${YELLOW}⊘${NC} CLAUDE.md already exists — skipped"
fi

# ─────────────────────────────────────────────
# Set up .claude/settings.json
# ─────────────────────────────────────────────

if [ ! -f ".claude/settings.json" ]; then
    mkdir -p .claude
    curl -sf "$BASE_URL/.claude/settings.json" -o ".claude/settings.json" 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} .claude/settings.json" || true
fi

# ─────────────────────────────────────────────
# Set up sync workflow
# ─────────────────────────────────────────────

mkdir -p .github/workflows
curl -sf "$BASE_URL/.github/workflows/sync-workers.yml" -o ".github/workflows/sync-workers.yml" 2>/dev/null && \
    echo -e "  ${GREEN}✓${NC} .github/workflows/sync-workers.yml" || true

# ─────────────────────────────────────────────
# Let there be Lyte.
# ─────────────────────────────────────────────

TOTAL=$((PRIMORDIAL_COUNT + WORKER_COUNT))

echo ""
echo -e "${CYAN}Let there be Lyte.${NC}"
echo ""
echo -e "${GREEN}⚡${NC} $TOTAL workers installed ($PRIMORDIAL_COUNT primordials + $WORKER_COUNT field workers)."
echo ""
echo "Next steps:"
echo "  1. Your AI reads CLAUDE.md → workers/router.md and becomes the Observer"
echo "  2. Primordial workers are ready — /guide, /architect, /keeper"
echo "  3. Invoke any worker by name (e.g., /frontend-developer, /content-writer)"
echo "  4. Or just describe what you need — the Observer dispatches automatically"
echo ""
echo -e "Workers learn. After work, knowledge is saved to"
echo -e ".lyte/memory/<worker>/knowledge.md — the insight and the reasoning."
echo -e "The Keeper curates knowledge into lessons over time."
echo ""
echo -e "${BLUE}Lyte Works${NC} — let's get Lyte."
echo ""
