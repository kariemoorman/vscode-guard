# vscode-guard

Detect, block, remove, & lock unwanted VS Code/ VSCodium extensions.

---

### How It Works

**Configuration:** Defines which extensions to block (`BLOCKLIST`), logging location (`LOG_FILE`), and user to monitor (`USER_NAME`) in `/etc/vscode_block.conf`.

**Detection:** Scans the user’s VS Code and VSCodium extension directories (`~/.vscode/extensions` and `~/.vscode-oss/extensions`) for installed extensions, on an hourly basis and at time of extension installation.

**Blocking & Removal:** Removes blocklisted extensions from `extensions.json` using `jq`. Sets extension directory permissions to `000` to prevent usage.

**Automation:** LaunchDaemons (`com.local.vscodeblocker.plist` and `*.watch.plist`) run the scripts automatically, keeping the blocklist enforced in real-time.

**Maintenance:** Users update the blocklist manually or programmatically. Detection scripts automatically apply configuration changes on the next run.

---

### Setup

Install Required Packages: 

```bash
brew install fswatch jq
```

Specify Configuration Variables:

```
# /etc/vscode_block.conf
# Configuration for VS Code/VSCodium extension blocker
ADMIN_EMAIL="itadmin@yourcompany.com"
BLOCKLIST=("ms-python.python" "vscodevim.vim" "redhat.java" "redhat.vscode-kaoto")
LOG_FILE="/var/log/vscode_extension_blocker.log"
USER_NAME=$(stat -f "%Su" /dev/console)
BLOCK_SCRIPT="/usr/local/bin/vscode_blocklist.sh"
```

- Replace an Entire Line:
  ```bash
  sudo sed -i '' 's/^BLOCKLIST=.*/BLOCKLIST=("ms-python.python" "vscodevim.vim" "redhat.java" "redhat.vscode-kaoto" "some.new.extension")/' /etc/vscode_block.conf
  ```

- Append to an Existing List:
  ```bash
  sudo sed -i '' '/^BLOCKLIST=/ s/)/ "<some.new.extension>")/' /etc/vscode_block.conf
  ```

Move Bash Scripts to `/usr/local/bin`, & Make Them Executable:

```bash
sudo chmod +x /usr/local/bin/vscode_blocklist.sh
sudo chmod +x /usr/local/bin/watch_vscode_extensions.sh
```

Move Configuration File to `/etc`:

```bash
/etc/vscode_block.conf
```

Move LaunchDaemons to `/Library/LaunchDaemons`:

```bash
/Library/LaunchDaemons/com.local.vscodeblocker.plist
/Library/LaunchDaemons/com.local.vscodeblocker.watch.plist
```

Set Permissions:

```
sudo chown root:wheel /etc/vscode_block.conf
sudo chmod 644 /etc/vscode_block.conf

sudo chown root:wheel /usr/local/bin/vscode_blocklist.sh
sudo chmod 755 /usr/local/bin/vscode_blocklist.sh

sudo chown root:wheel /usr/local/bin/watch_vscode_extensions.sh
sudo chmod 755 /usr/local/bin/watch_vscode_extensions.sh

sudo chown root:wheel /Library/LaunchDaemons/com.local.vscodeblocker.plist
sudo chown root:wheel /Library/LaunchDaemons/com.local.vscodeblocker.watch.plist
sudo chmod 644 /Library/LaunchDaemons/com.local.vscodeblocker*.plist
```

Load LaunchDaemons:

```bash
sudo launchctl load /Library/LaunchDaemons/com.local.vscodeblocker.plist
sudo launchctl start com.local.vscodeblocker

sudo launchctl load /Library/LaunchDaemons/com.local.vscodeblocker.watch.plist
sudo launchctl start com.local.vscodeblocker.watch
```

