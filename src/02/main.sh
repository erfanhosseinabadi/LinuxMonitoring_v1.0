#!/bin/bash

# Source all function files
source ./config.sh
source ./network.sh
source ./system.sh
source ./data_collection.sh
source ./output.sh

# Main execution function
main() {
    echo "System Information Collector v$SCRIPT_VERSION"
    echo "======================================"
    
    # Collect all data
    collect_system_data
    
    # Display information
    display_system_info
    
    # Ask about saving
    echo
    read -p "Would you like to save this information to a file? (Y/N): " answer
    
    case "${answer^^}" in
        Y|YES)
            save_to_file
            ;;
        *)
            echo "Data not saved."
            ;;
    esac
}

# Run main function
main "$@"
