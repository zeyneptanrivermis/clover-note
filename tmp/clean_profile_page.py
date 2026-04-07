import sys

file_path = r'c:\Users\zeynep\Desktop\AcademicNotesPlatform\mobile\lib\features\profile\presentation\pages\profile_page.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    lines = f.readlines()

new_lines = []
skip = False
for line in lines:
    if '<<<<<<< Updated upstream' in line:
        skip = True
        continue
    if '=======' in line:
        skip = False
        continue
    if '>>>>>>> Stashed changes' in line:
        continue
    if not skip:
        new_lines.append(line)

with open(file_path, 'w', encoding='utf-8') as f:
    f.writelines(new_lines)

print("Cleaned all merge markers and kept stashed versions.")
