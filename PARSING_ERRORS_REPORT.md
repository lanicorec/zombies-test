# Parsing Errors Report - Godot 4.x Migration Issues

## Summary
This project is configured for **Godot 4.2** (see `project.godot` line 9), but contains code using **Godot 3.x APIs** that have been deprecated or changed in Godot 4.x.

---

## Critical Errors

### 1. Deprecated `Directory` Class (4 occurrences)
**Issue:** `Directory.new()` was removed in Godot 4.x and replaced with `DirAccess`.

**Files affected:**
- `utils/save/save_manager.gd`:
  - Line 28: `var dir = Directory.new()`
  - Line 287: `var dir = Directory.new()`
  - Line 326: `var dir = Directory.new()`
  
- `scripts/ui/leaderboards/leaderboard_manager.gd`:
  - Line 30: `var dir = Directory.new()`

**Fix:** Replace with `DirAccess.open()` or `DirAccess.make_dir_recursive()`

---

### 2. Deprecated `JSON.parse_string()` Usage (5 occurrences)
**Issue:** While `JSON.parse_string()` exists in Godot 4.x, the error handling pattern used is outdated. In Godot 4.x, it returns `null` on failure but doesn't provide error details.

**Files affected:**
- `utils/save/save_manager.gd`:
  - Line 89: `var data = JSON.parse_string(json)`
  - Line 315: `var data = JSON.parse_string(json)`
  - Line 356: `var data = JSON.parse_string(json)`
  - Line 395: `return JSON.parse_string(json)`
  
- `scripts/ui/leaderboards/leaderboard_manager.gd`:
  - Line 112: `var data = JSON.parse_string(json)`

**Fix:** Use `JSON.new().parse_string()` with proper error checking via `JSON.get_error_message()`

---

### 3. Potential Null Reference Errors
**Issue:** Several locations don't properly validate JSON parse results before accessing properties.

**Example at line 395 in save_manager.gd:**
```gdscript
return JSON.parse_string(json)  # Could return null!
```

**Risk:** If JSON parsing fails, this returns `null` which could cause runtime errors when the caller tries to use the result as a Dictionary.

---

## Additional Potential Issues

### 4. File Access Pattern
While `FileAccess.open()` is correct for Godot 4.x, some error handling could be improved by checking `FileAccess.get_open_error()` for specific error messages.

### 5. String Formatting
Some string formatting uses `%` operator which works but `%s` formatting is more robust in Godot 4.x.

---

## Recommended Fixes Priority

1. **HIGH**: Replace all `Directory.new()` with `DirAccess`
2. **HIGH**: Add proper null checks after JSON parsing
3. **MEDIUM**: Improve JSON error reporting
4. **LOW**: Review all API calls for Godot 4.x compatibility

---

## Commands to Find Issues

```bash
# Find Directory usage
grep -rn "Directory.new" /workspace --include="*.gd"

# Find JSON.parse_string usage  
grep -rn "JSON.parse_string" /workspace --include="*.gd"

# Find potential null issues
grep -rn "JSON.parse_string" /workspace --include="*.gd" -A 3
```

