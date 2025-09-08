#!/usr/bin/env python3
import re
import os

# Files to fix
files_to_fix = [
    'lib/features/reviews/data/services/review_service.dart',
    'lib/features/search/data/services/search_service.dart',
    'lib/features/support/data/services/support_ticket_service.dart'
]

def fix_remaining_api_exceptions(file_path):
    """Fix remaining ApiException constructor calls to use named parameters"""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        original_content = content
        
        # Pattern for multi-line ApiException with first param positional and second named
        # Example: ApiException(\n  'message',\n  statusCode: 400,\n)
        pattern1 = r"ApiException\(\s*([^,\n]+),\s*statusCode:\s*([^,\)]+),?\s*\)"
        replacement1 = r"ApiException(\n            message: \1,\n            statusCode: \2,\n          )"
        content = re.sub(pattern1, replacement1, content, flags=re.MULTILINE | re.DOTALL)
        
        # Pattern for single line ApiException with first param positional  
        # Example: ApiException('message', statusCode: 400)
        pattern2 = r"ApiException\(\s*([^,\)]+),\s*statusCode:\s*([^,\)]+)\s*\)"
        replacement2 = r"ApiException(message: \1, statusCode: \2)"
        content = re.sub(pattern2, replacement2, content)
        
        # Pattern for simple ApiException with just message positional
        # Example: ApiException('simple message')
        pattern3 = r"throw\s+ApiException\(\s*([^,\)]+)\s*\);"
        def replace_simple(match):
            param = match.group(1).strip()
            if "message:" not in param:
                return f"throw ApiException(message: {param});"
            return match.group(0)
        content = re.sub(pattern3, replace_simple, content)
        
        if content != original_content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f"Fixed remaining patterns in {file_path}")
            return True
        else:
            print(f"No remaining patterns found in {file_path}")
            return False
            
    except Exception as e:
        print(f"Error processing {file_path}: {e}")
        return False

def main():
    """Main function to fix remaining ApiException patterns"""
    print("Fixing remaining ApiException constructor calls...")
    
    for file_path in files_to_fix:
        if os.path.exists(file_path):
            fix_remaining_api_exceptions(file_path)
        else:
            print(f"File not found: {file_path}")
    
    print("Done!")

if __name__ == "__main__":
    main()