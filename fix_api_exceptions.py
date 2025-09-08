#!/usr/bin/env python3
import re
import os

# Files to fix
files_to_fix = [
    'lib/features/booking/data/services/booking_service.dart',
    'lib/features/preferences/data/services/user_preferences_service.dart',
    'lib/features/reviews/data/services/review_service.dart',
    'lib/features/search/data/services/search_service.dart',
    'lib/features/support/data/services/support_ticket_service.dart'
]

def fix_api_exceptions(file_path):
    """Fix ApiException constructor calls to use named parameters"""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        original_content = content
        
        # Pattern 1: ApiException('message', statusCode)
        pattern1 = r"ApiException\('([^']+)',\s*(\d+)\)"
        replacement1 = r"ApiException(message: '\1', statusCode: \2)"
        content = re.sub(pattern1, replacement1, content)
        
        # Pattern 2: ApiException("message", statusCode)
        pattern2 = r'ApiException\("([^"]+)",\s*(\d+)\)'
        replacement2 = r'ApiException(message: "\1", statusCode: \2)'
        content = re.sub(pattern2, replacement2, content)
        
        # Pattern 3: ApiException('single message')
        pattern3 = r"ApiException\('([^']+)'\)"
        replacement3 = r"ApiException(message: '\1')"
        content = re.sub(pattern3, replacement3, content)
        
        # Pattern 4: ApiException("single message")
        pattern4 = r'ApiException\("([^"]+)"\)'
        replacement4 = r'ApiException(message: "\1")'
        content = re.sub(pattern4, replacement4, content)
        
        # Pattern 5: ApiException(data['message'] ?? 'Default', statusCode)
        pattern5 = r"ApiException\(([^,]+),\s*(\d+)\)"
        replacement5 = r"ApiException(message: \1, statusCode: \2)"
        content = re.sub(pattern5, replacement5, content)
        
        # Pattern 6: Multi-line ApiException with positional args
        pattern6 = r"ApiException\(\s*'([^']+)',\s*(\w+\.\w+),?\s*\)"
        replacement6 = r"ApiException(\n          message: '\1',\n          statusCode: \2,\n        )"
        content = re.sub(pattern6, replacement6, content, flags=re.MULTILINE)
        
        # Pattern 7: ApiException(response.statusCode, someValue) - special cases
        pattern7 = r"throw\s+ApiException\(\s*([^,\)]+)\s*\);"
        matches = re.finditer(pattern7, content)
        for match in matches:
            if "message:" not in match.group(1):
                old_construct = match.group(0)
                param = match.group(1).strip()
                if param.startswith("'") or param.startswith('"'):
                    # It's a string literal
                    new_construct = f"throw ApiException(message: {param});"
                else:
                    # It's a variable or expression, treat as message
                    new_construct = f"throw ApiException(message: {param});"
                content = content.replace(old_construct, new_construct)
        
        if content != original_content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f"Fixed {file_path}")
            return True
        else:
            print(f"No changes needed in {file_path}")
            return False
            
    except Exception as e:
        print(f"Error processing {file_path}: {e}")
        return False

def main():
    """Main function to fix all files"""
    print("Fixing ApiException constructor calls...")
    
    for file_path in files_to_fix:
        if os.path.exists(file_path):
            fix_api_exceptions(file_path)
        else:
            print(f"File not found: {file_path}")
    
    print("Done!")

if __name__ == "__main__":
    main()