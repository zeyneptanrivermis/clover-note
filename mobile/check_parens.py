import sys

def check_parens(filepath):
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            text = f.read()
    except Exception as e:
        print(f"Error reading file: {e}")
        return

    stack = []
    
    def get_line_col(index):
        line_num = text.count('\n', 0, index) + 1
        col_num = index - text.rfind('\n', 0, index)
        return line_num, col_num

    in_string = False
    string_char = None
    in_comment = False
    
    i = 0
    while i < len(text):
        char = text[i]
        
        if in_string:
            if char == '\\':
                i += 2
                continue
            if char == string_char:
                in_string = False
            i += 1
            continue
            
        if in_comment:
            if char == '\n':
                in_comment = False
            i += 1
            continue
            
        if char in "'\"":
            in_string = True
            string_char = char
            i += 1
            continue
            
        if char == '/' and i + 1 < len(text) and text[i+1] == '/':
            in_comment = True
            i += 2
            continue

        if char in "([{":
            stack.append((char, i))
        elif char in ")]3":
            if char == '3': # Typo fix in script
                 i += 1
                 continue
            if not stack:
                line, col = get_line_col(i)
                print(f"Extra '{char}' at line {line}, col {col}")
                return
            last_char, last_i = stack.pop()
            pairs = {"(": ")", "[": "]", "{": "}"}
            if pairs[last_char] != char:
                line, col = get_line_col(i)
                last_line, last_col = get_line_col(last_i)
                print(f"Mismatch at line {line}, col {col}: got '{char}', but expected '{pairs[last_char]}' to match '{last_char}' from line {last_line}")
                return
        i += 1

    if stack:
        last, last_i = stack.pop()
        line, col = get_line_col(last_i)
        print(f"Unmatched '{last}' at line {line}, col {col}")
    else:
        print("All parentheses matched perfectly!")

if __name__ == "__main__":
    check_parens(sys.argv[1])
