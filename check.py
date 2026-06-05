import os
script_dir = r'c:\Users\pon85\OneDrive\Документи\digital-swirl-engine-(2)\scripts'
for root, _, files in os.walk(script_dir):
    for f in files:
        if f.endswith('.gd'):
            path = os.path.join(root, f)
            with open(path, 'r', encoding='utf-8') as file:
                lines = file.readlines()
                for i in range(len(lines)):
                    if lines[i].count('"') % 2 != 0:
                        print('Broken quotes in', f, 'line', i+1, ':', lines[i].strip())
