import math
import re

path = r"c:\Users\pon85\OneDrive\Документи\digital-swirl\scenes\player.tscn"

with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()

# Find TrailsNode3D and Spindashball to know where to insert/replace
start_idx = -1
end_idx = -1

for i, line in enumerate(lines):
    if 'name="TrailsNode3D"' in line:
        start_idx = i
    if start_idx != -1 and i > start_idx and ('[node' in line or 'uid="' in line):
        # Stop at the next node definition
        if 'CameraPivot' in line:
            end_idx = i
            break

if start_idx == -1:
    print("TrailsNode3D not found")
    exit()

# Generate 20 symmetric markers
radius = 0.55
z = 0.2
markers = []
# 10 markers on the right side (from bottom to top)
for i in range(10):
    angle = -math.pi/2 + (i * math.pi / 9) # spread 180 degrees
    x = math.cos(angle) * radius
    y = math.sin(angle) * radius
    markers.append((x, y))

new_block = [
    '[node name="TrailsNode3D" type="Node3D" parent="Visual"]\n',
    'transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.24, 0)\n',
    'visible = false\n\n'
]

# Right side
for i, (x, y) in enumerate(markers):
    new_block.append(f'[node name="MarkerR{i+1}" type="Marker3D" parent="Visual/TrailsNode3D"]\n')
    new_block.append(f'transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {x:.6f}, {y:.6f}, {z:.6f})\n\n')

# Left side (mirrored)
for i, (x, y) in enumerate(reversed(markers)):
    # exclude center axis if they overlap? No, with math.pi/9 they overlap at top and bottom.
    # Let's just use 10 distinct ones.
    pass

# Better approach for 20 unique markers:
final_markers = []
for i in range(10):
    angle = -math.pi/2 + (i * math.pi / 10) + (math.pi / 20)
    x = math.cos(angle) * radius
    y = math.sin(angle) * radius
    final_markers.append((x, y))

new_block = [
    '[node name="TrailsNode3D" type="Node3D" parent="Visual"]\n',
    'transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.24, 0)\n',
    'visible = false\n\n'
]

# Right
for i, (x, y) in enumerate(final_markers):
    new_block.append(f'[node name="MarkerR{i+1}" type="Marker3D" parent="Visual/TrailsNode3D"]\n')
    new_block.append(f'transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {x:.6f}, {y:.6f}, {z:.6f})\n\n')

# Left
for i, (x, y) in enumerate(reversed(final_markers)):
    new_block.append(f'[node name="MarkerL{i+1}" type="Marker3D" parent="Visual/TrailsNode3D"]\n')
    new_block.append(f'transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {-x:.6f}, {y:.6f}, {z:.6f})\n\n')

# Replace the lines
final_lines = lines[:start_idx] + new_block + lines[end_idx:]

with open(path, "w", encoding="utf-8") as f:
    f.writelines(final_lines)

print("Symmetric markers generated")
