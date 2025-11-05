#!/usr/bin/env bash

# bootstrap.sh - Automated setup script for LeanInTo project
# This script installs elan (Lean version manager) and sets up the development environment

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${BLUE}ℹ ${NC}$1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_header() {
    echo ""
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}  LeanInTo Bootstrap Script${NC}"
    echo -e "${BLUE}================================${NC}"
    echo ""
}

# Check if running on supported OS
check_os() {
    print_info "Checking operating system..."

    case "$(uname -s)" in
        Linux*)     OS=Linux;;
        Darwin*)    OS=macOS;;
        CYGWIN*|MINGW*|MSYS*) OS=Windows;;
        *)          OS="UNKNOWN";;
    esac

    if [ "$OS" = "UNKNOWN" ]; then
        print_error "Unsupported operating system"
        exit 1
    fi

    print_success "Operating system: $OS"
}

# Check if elan is installed
check_elan() {
    print_info "Checking for elan installation..."

    if command -v elan &> /dev/null; then
        ELAN_VERSION=$(elan --version | head -n 1)
        print_success "elan is already installed: $ELAN_VERSION"
        return 0
    else
        print_warning "elan is not installed"
        return 1
    fi
}

# Install elan
install_elan() {
    print_info "Installing elan (Lean version manager)..."

    if [ "$OS" = "Windows" ]; then
        print_error "Please install elan manually on Windows:"
        print_error "Download from: https://github.com/leanprover/elan/releases"
        exit 1
    fi

    # Download and run elan installer
    curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh -s -- -y

    # Source the cargo environment to make elan available
    if [ -f "$HOME/.elan/env" ]; then
        source "$HOME/.elan/env"
    fi

    # Add to current shell
    export PATH="$HOME/.elan/bin:$PATH"

    print_success "elan installed successfully"
}

# Verify elan installation
verify_elan() {
    print_info "Verifying elan installation..."

    if ! command -v elan &> /dev/null; then
        print_error "elan is not in PATH. Please restart your terminal or run:"
        print_error "  source ~/.elan/env"
        exit 1
    fi

    print_success "elan is properly configured"
}

# Setup Lean toolchain
setup_lean() {
    print_info "Setting up Lean toolchain..."

    # elan will read lean-toolchain and install the correct version
    if [ -f "lean-toolchain" ]; then
        LEAN_VERSION=$(cat lean-toolchain)
        print_info "Installing Lean version: $LEAN_VERSION"
        elan toolchain install "$LEAN_VERSION"
        print_success "Lean toolchain installed"
    else
        print_error "lean-toolchain file not found!"
        exit 1
    fi
}

# Verify Lean and Lake
verify_tools() {
    print_info "Verifying Lean and Lake installation..."

    if command -v lean &> /dev/null; then
        LEAN_VERSION=$(lean --version | head -n 1)
        print_success "Lean: $LEAN_VERSION"
    else
        print_error "lean command not found"
        exit 1
    fi

    if command -v lake &> /dev/null; then
        LAKE_VERSION=$(lake --version | head -n 1)
        print_success "Lake: $LAKE_VERSION"
    else
        print_error "lake command not found"
        exit 1
    fi
}

# Build the project
build_project() {
    print_info "Building the project with Lake..."

    lake build

    print_success "Project built successfully"
}

# Print next steps
print_next_steps() {
    echo ""
    echo -e "${GREEN}================================${NC}"
    echo -e "${GREEN}  Setup Complete!${NC}"
    echo -e "${GREEN}================================${NC}"
    echo ""
    echo "Next steps:"
    echo ""
    echo "  1. If this is a new shell session, activate elan:"
    echo -e "     ${BLUE}source ~/.elan/env${NC}"
    echo ""
    echo "  2. Build the project:"
    echo -e "     ${BLUE}lake build${NC}"
    echo ""
    echo "  3. Run the executable:"
    echo -e "     ${BLUE}lake exe leaninto${NC}"
    echo ""
    echo "  4. Start coding!"
    echo "     - Open this directory in VS Code with the Lean 4 extension"
    echo "     - Edit files in the LeanInTo/ directory"
    echo "     - See README.md for more information"
    echo ""
}

# Main execution
main() {
    print_header

    check_os

    if check_elan; then
        # elan is already installed
        verify_elan
    else
        # elan needs to be installed
        echo ""
        read -p "elan is not installed. Would you like to install it now? (y/n) " -n 1 -r
        echo ""

        if [[ $REPLY =~ ^[Yy]$ ]]; then
            install_elan
            verify_elan
        else
            print_warning "Skipping elan installation"
            print_info "You can install elan manually later by running:"
            print_info "  curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh"
            exit 0
        fi
    fi

    setup_lean
    verify_tools

    echo ""
    read -p "Would you like to build the project now? (y/n) " -n 1 -r
    echo ""

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        build_project
    else
        print_info "Skipping project build"
        print_info "You can build later by running: lake build"
    fi

    print_next_steps
}

# Run main function
main
