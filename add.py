
from pathlib import Path
import re

PRESET_DIR = Path("/Users/jignahiteshaghera/Downloads/Horizon/app_horizon/lib/screens")

def to_pascal(name):
    return "".join(word.capitalize() for word in re.split(r"[^a-zA-Z0-9]+", name) if word)

def to_snake(name):
    return re.sub(r"(?<!^)(?=[A-Z])", "_", name).lower()

print("\nFlutter Screen Generator")
print("1. Stateless Widget")
print("2. Stateful Widget")

choice = input("Select widget type (1/2): ").strip()
screen = input("Enter screen name: ").strip()

if choice not in ("1", "2") or not screen:
    print("Invalid input!")
    exit()

name = to_pascal(screen)
file_name = to_snake(name) + ".dart"

if choice == "1":
    widget = f"""import 'package:flutter/material.dart';

class {name} extends StatelessWidget {{
  const {name}({{super.key}});

  @override
  Widget build(BuildContext context) {{
    return Scaffold(
      appBar: AppBar(title: const Text('{name}')),
      body: const Center(
        child: Text('{name} Screen'),
      ),
    );
  }}
}}
"""
else:
    widget = f"""import 'package:flutter/material.dart';

class {name} extends StatefulWidget {{
  const {name}({{super.key}});

  @override
  State<{name}> createState() => _{name}State();
}}

class _{name}State extends State<{name}> {{
  @override
  Widget build(BuildContext context) {{
    return Scaffold(
      appBar: AppBar(title: const Text('{name}')),
      body: const Center(
        child: Text('{name} Screen'),
      ),
    );
  }}
}}
"""

PRESET_DIR.mkdir(exist_ok=True)
file_path = PRESET_DIR / file_name

if file_path.exists():
    print(f"File already exists: {file_path}")
else:
    file_path.write_text(widget)
    print(f"\nCreated successfully: {file_path}")
