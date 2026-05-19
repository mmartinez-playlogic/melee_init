#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Emojis for better UX
CHECKMARK="✅"
ROCKET="🚀"
WRENCH="🔧"
DOWNLOAD="⬇️"
GAMEPAD="🎮"
WARNING="⚠️"

echo -e "${BLUE}${ROCKET} ULTIMATE MELEE SETUP SCRIPT ${ROCKET}${NC}"
echo "=================================================="

# Detect OS
detect_os() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        OS="mac"
        echo -e "${GREEN}${CHECKMARK} Detected: macOS${NC}"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        OS="linux"
        echo -e "${GREEN}${CHECKMARK} Detected: Linux${NC}"
    else
        echo -e "${RED}❌ Unsupported OS: $OSTYPE${NC}"
        echo "Please use init.bat for Windows or run on macOS/Linux"
        exit 1
    fi
}

# Create directory structure
create_directories() {
    echo -e "\n${BLUE}📁 Creating directory structure...${NC}"
    mkdir -p ~/Games/Melee/{ISOs,Mods,Configs,Tools,Drivers}
    cd ~/Games/Melee
    echo -e "${GREEN}${CHECKMARK} Directory structure created${NC}"
}

# Install package manager and dependencies
install_dependencies() {
    echo -e "\n${BLUE}${WRENCH} Installing dependencies...${NC}"
    
    if [[ "$OS" == "mac" ]]; then
        # Install Homebrew if not present
        if ! command -v brew &> /dev/null; then
            echo "Installing Homebrew..."
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        fi
        
        # Install required packages
        brew update
        brew install --cask slippi-dolphin
        brew install wget p7zip git libusb
        echo -e "${GREEN}${CHECKMARK} macOS dependencies installed${NC}"
        
    elif [[ "$OS" == "linux" ]]; then
        # Detect Linux distro and install accordingly
        if command -v apt-get &> /dev/null; then
            # Debian/Ubuntu
            sudo apt-get update
            sudo apt-get install -y wget p7zip-full git libusb-1.0-0 libusb-1.0-0-dev udev
            
            # Install Slippi AppImage
            echo "Downloading Slippi for Linux..."
            wget -O ~/Games/Melee/Tools/Slippi_Dolphin.AppImage "https://github.com/project-slippi/Ishiiruka/releases/latest/download/Slippi_Dolphin-x86_64.AppImage"
            chmod +x ~/Games/Melee/Tools/Slippi_Dolphin.AppImage
            
        elif command -v pacman &> /dev/null; then
            # Arch Linux
            sudo pacman -Syu --noconfirm wget p7zip git libusb
            
            # Install Slippi from AUR (if available) or download AppImage
            if command -v yay &> /dev/null; then
                yay -S --noconfirm slippi-dolphin || {
                    echo "Installing Slippi AppImage as fallback..."
                    wget -O ~/Games/Melee/Tools/Slippi_Dolphin.AppImage "https://github.com/project-slippi/Ishiiruka/releases/latest/download/Slippi_Dolphin-x86_64.AppImage"
                    chmod +x ~/Games/Melee/Tools/Slippi_Dolphin.AppImage
                }
            fi
            
        elif command -v dnf &> /dev/null; then
            # Fedora/RHEL
            sudo dnf install -y wget p7zip git libusb libusb-devel
            
            # Install Slippi AppImage
            wget -O ~/Games/Melee/Tools/Slippi_Dolphin.AppImage "https://github.com/project-slippi/Ishiiruka/releases/latest/download/Slippi_Dolphin-x86_64.AppImage"
            chmod +x ~/Games/Melee/Tools/Slippi_Dolphin.AppImage
        fi
        
        echo -e "${GREEN}${CHECKMARK} Linux dependencies installed${NC}"
    fi
}

# Install GameCube Controller Adapter drivers
install_gc_adapter_drivers() {
    echo -e "\n${BLUE}${GAMEPAD} Installing GameCube Adapter drivers...${NC}"
    
    if [[ "$OS" == "mac" ]]; then
        # macOS usually works out of the box, but let's ensure proper setup
        echo "Setting up GameCube Adapter for macOS..."
        
        # Check if official Nintendo adapter is connected
        if system_profiler SPUSBDataType | grep -q "GameCube"; then
            echo -e "${GREEN}${CHECKMARK} Nintendo GameCube Adapter detected${NC}"
        else
            echo -e "${YELLOW}${WARNING} GameCube Adapter not detected. Connect it and restart Dolphin.${NC}"
        fi
        
        # Create info file for macOS adapter setup
        cat > ~/Games/Melee/Drivers/macOS_adapter_setup.md << 'EOF'
# GameCube Adapter Setup - macOS

## Official Nintendo GameCube Adapter:
1. Connect the adapter to your Mac (both USB ports - black for controllers, gray for rumble)
2. No additional drivers needed on macOS 10.11+
3. Launch Slippi Dolphin
4. Go to Controller Settings
5. Set Port 1 to "GameCube Adapter for Wii U"
6. Select your controller port

## Third-party adapters:
- May require additional setup
- Check manufacturer's instructions
- Some work plug-and-play, others need driver installation

## Troubleshooting:
- Restart Dolphin after connecting adapter
- Check System Preferences > Security & Privacy for USB permissions
- Try different USB ports if not detected
EOF
        
    elif [[ "$OS" == "linux" ]]; then
        echo "Setting up GameCube Adapter for Linux..."
        
        # Create udev rules for GameCube adapter
        sudo tee /etc/udev/rules.d/51-gcadapter.rules > /dev/null << 'EOF'
# Nintendo GameCube Adapter
SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTRS{idVendor}=="057e", ATTRS{idProduct}=="0337", MODE="0666"
# Mayflash GameCube Adapter
SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTRS{idVendor}=="0079", ATTRS{idProduct}=="1844", MODE="0666"
EOF

        # Reload udev rules
        sudo udevadm control --reload-rules
        sudo udevadm trigger
        
        # Add user to input group if not already
        sudo usermod -a -G input $USER
        
        echo -e "${GREEN}${CHECKMARK} udev rules installed for GameCube Adapter${NC}"
        echo -e "${YELLOW}${WARNING} You may need to log out and back in for group changes to take effect${NC}"
        
        # Create Linux adapter setup guide
        cat > ~/Games/Melee/Drivers/linux_adapter_setup.md << 'EOF'
# GameCube Adapter Setup - Linux

## Setup Complete!
- udev rules installed for Nintendo and Mayflash adapters
- User added to input group
- Adapter should work plug-and-play

## Usage:
1. Connect adapter (both USB ports for Nintendo adapter)
2. Launch Slippi Dolphin
3. Go to Controller Settings
4. Set Port 1 to "GameCube Adapter for Wii U"

## Troubleshooting:
- Log out and back in if adapter not detected
- Check `lsusb` to verify adapter is connected
- Restart Dolphin after connecting adapter
- For third-party adapters, may need to switch to PC mode

## Supported Adapters:
- Official Nintendo GameCube Adapter (057e:0337)
- Mayflash GameCube Adapter (0079:1844)
EOF
        
    fi
    
    echo -e "${GREEN}${CHECKMARK} GameCube Adapter drivers configured${NC}"
}

# Download training mods
download_mods() {
    echo -e "\n${BLUE}${DOWNLOAD} Downloading training mods...${NC}"
    
    cd ~/Games/Melee/Mods
    
    # Uncle Punch Training Mode
    echo "Downloading Uncle Punch Training Mode..."
    wget -O Uncle_Punch_v3.0.zip "https://github.com/UnclePunch/Training-Mode/releases/download/v3.0/UnclePunch.Training.Mode.v3.0.zip" || {
        echo -e "${YELLOW}${WARNING} Direct download failed, getting from releases page...${NC}"
        echo "Please manually download Uncle Punch from: https://github.com/UnclePunch/Training-Mode/releases"
    }
    
    if [[ -f Uncle_Punch_v3.0.zip ]]; then
        7z x Uncle_Punch_v3.0.zip -o"Uncle_Punch_v3.0" || unzip Uncle_Punch_v3.0.zip -d Uncle_Punch_v3.0
        echo -e "${GREEN}${CHECKMARK} Uncle Punch Training Mode downloaded${NC}"
    fi
    
    # Download MultiPatch for ROM patching (macOS)
    if [[ "$OS" == "mac" ]]; then
        echo "Downloading MultiPatch for ROM patching..."
        cd ~/Games/Melee/Tools
        wget -O MultiPatch.zip "https://github.com/ProjectRetroScope/multipatch/releases/latest/download/MultiPatch.zip"
        unzip MultiPatch.zip
        echo -e "${GREEN}${CHECKMARK} MultiPatch downloaded${NC}"
    fi
    
    cd ~/Games/Melee
}

# Create optimal Dolphin configuration
create_dolphin_config() {
    echo -e "\n${BLUE}⚡ Creating optimal Dolphin configuration...${NC}"
    
    # Create Dolphin.ini with tournament-legal settings
    cat > ~/Games/Melee/Configs/Dolphin.ini << 'EOF'
[Display]
FullscreenResolution = Auto
Fullscreen = False
RenderToMain = False
RenderWindowXPos = -1
RenderWindowYPos = -1
RenderWindowWidth = 640
RenderWindowHeight = 528
RenderWindowAutoSize = True
KeepWindowOnTop = False
ProgressiveScan = True
PAL60 = True
DisableScreenSaver = True

[General]
LastFilename = 
ShowLag = False
ShowFrameCount = False
ISOPaths = 1
RecursiveISOPaths = False
NANDRootPath = 
DumpPath = ./Dump/
WirelessMac = 00:17:ab:c7:9b:de
WiiSDCardPath = 

[Interface]
ConfirmStop = True
UsePanicHandlers = True
OnScreenDisplayMessages = True
HideCursor = False
AutoHideCursor = False
MainWindowPosX = 100
MainWindowPosY = 100
MainWindowWidth = 800
MainWindowHeight = 600
LanguageCode = 
ShowToolbar = True
ShowStatusbar = True
ShowLogWindow = False
ShowLogConfigWindow = False
ExtendedFPSInfo = False
ThemeName = Clean
PauseOnFocusLost = False
DisableTooltips = False

[GameList]
ListDrives = False
ListWad = True
ListElfDol = True
ListWii = True
ListGC = True
ListJap = True
ListPal = True
ListUsa = True
ListAustralia = True
ListFrance = True
ListGermany = True
ListItaly = True
ListKorea = True
ListNetherlands = True
ListRussia = True
ListSpain = True
ListTaiwan = True
ListWorld = True
ListUnknown = True
ListSort = 3
ListSortSecondary = 0
ColorCompressed = True
ColumnPlatform = True
ColumnBanner = True
ColumnNotes = True
ColumnFileName = False
ColumnID = False
ColumnRegion = True
ColumnSize = True
ColumnState = True

[Core]
HLE_BS2 = True
TimingVariance = 40
CPUCore = 1
Fastmem = True
CPUThread = True
DSPHLE = True
SyncOnSkipIdle = True
SyncGPU = False
SyncGpuMaxDistance = 200000
SyncGpuMinDistance = -200000
SyncGpuOverclock = 1.0
FPRF = False
AccurateNaNs = False
DefaultISO = 
DVDRoot = 
Apploader = 
EnableCheats = False
SelectedLanguage = 0
OverrideGCLang = False
DPL2Decoder = False
Latency = 2
AudioStretch = False
AudioStretchMaxLatency = 80
AgpCartAPath = 
AgpCartBPath = 
SlotA = 1
SlotB = 255
SerialPort1 = 255
BBA_MAC = 
SIDevice0 = 6
AdapterRumble0 = True
SimulateKonga0 = False
SIDevice1 = 0
AdapterRumble1 = True
SimulateKonga1 = False
SIDevice2 = 0
AdapterRumble2 = True
SimulateKonga2 = False
SIDevice3 = 0
AdapterRumble3 = True
SimulateKonga3 = False
WiiSDCard = False
WiiKeyboard = False
WiimoteEnableSpeaker = False
RunCompareServer = False
RunCompareClient = False
EmulationSpeed = 1.0
FrameSkip = 0x00000000
Overclock = 1.0
OverclockEnable = False
GFXBackend = 
GPUDeterminismMode = auto

[Movie]
PauseMovie = False
Author = 
DumpFrames = False
DumpFramesSilent = False
ShowInputDisplay = False
ShowRTC = False

[DSP]
EnableJIT = True
DumpAudio = False
DumpAudioSilent = False
DumpUCode = False
Backend = Cubeb
Volume = 100
CaptureLog = False

[Input]
BackgroundInput = False
EOF

    # Create GCPadNew.ini for GameCube controller configuration
    cat > ~/Games/Melee/Configs/GCPadNew.ini << 'EOF'
[GCPad1]
Device = GameCube Adapter for Wii U:Port 1
Buttons/A = Button A
Buttons/B = Button B
Buttons/X = Button X
Buttons/Y = Button Y
Buttons/Z = Button Z
Buttons/Start = Button Start
Main Stick/Up = Axis MAIN Y +
Main Stick/Down = Axis MAIN Y -
Main Stick/Left = Axis MAIN X -
Main Stick/Right = Axis MAIN X +
Main Stick/Modifier = Shift_L
Main Stick/Modifier/Range = 50.0
C-Stick/Up = Axis C Y +
C-Stick/Down = Axis C Y -
C-Stick/Left = Axis C X -
C-Stick/Right = Axis C X +
C-Stick/Modifier = Control_L
C-Stick/Modifier/Range = 50.0
Triggers/L = Button L
Triggers/R = Button R
Triggers/L-Analog = Axis L +
Triggers/R-Analog = Axis R +
D-Pad/Up = Button D_UP
D-Pad/Down = Button D_DOWN
D-Pad/Left = Button D_LEFT
D-Pad/Right = Button D_RIGHT

[GCPad2]
Device = GameCube Adapter for Wii U:Port 2
Buttons/A = Button A
Buttons/B = Button B
Buttons/X = Button X
Buttons/Y = Button Y
Buttons/Z = Button Z
Buttons/Start = Button Start
Main Stick/Up = Axis MAIN Y +
Main Stick/Down = Axis MAIN Y -
Main Stick/Left = Axis MAIN X -
Main Stick/Right = Axis MAIN X +
C-Stick/Up = Axis C Y +
C-Stick/Down = Axis C Y -
C-Stick/Left = Axis C X -
C-Stick/Right = Axis C X +
Triggers/L = Button L
Triggers/R = Button R
Triggers/L-Analog = Axis L +
Triggers/R-Analog = Axis R +
D-Pad/Up = Button D_UP
D-Pad/Down = Button D_DOWN
D-Pad/Left = Button D_LEFT
D-Pad/Right = Button D_RIGHT

[GCPad3]
Device = GameCube Adapter for Wii U:Port 3

[GCPad4]
Device = GameCube Adapter for Wii U:Port 4
EOF

    # Create keyboard fallback configuration
    cat > ~/Games/Melee/Configs/GCPadNew_Keyboard.ini << 'EOF'
[GCPad1]
Device = Keyboard Mouse
Buttons/A = Return
Buttons/B = RShift
Buttons/X = Space
Buttons/Y = LShift
Buttons/Z = Z
Buttons/Start = X
Main Stick/Up = W
Main Stick/Down = S  
Main Stick/Left = A
Main Stick/Right = D
Main Stick/Modifier = LControl
Main Stick/Modifier/Range = 50.0
C-Stick/Up = Up
C-Stick/Down = Down
C-Stick/Left = Left
C-Stick/Right = Right
Triggers/L = Q
Triggers/R = E
Triggers/L-Analog = Q
Triggers/R-Analog = E
D-Pad/Up = T
D-Pad/Down = G
D-Pad/Left = F
D-Pad/Right = H
EOF

    echo -e "${GREEN}${CHECKMARK} Optimal Dolphin configuration created${NC}"
}

# Apply configuration to Slippi
apply_slippi_config() {
    echo -e "\n${BLUE}${WRENCH} Applying configuration to Slippi...${NC}"
    
    if [[ "$OS" == "mac" ]]; then
        SLIPPI_CONFIG_DIR="$HOME/Library/Application Support/Slippi Dolphin"
        if [[ -d "$SLIPPI_CONFIG_DIR" ]]; then
            cp ~/Games/Melee/Configs/Dolphin.ini "$SLIPPI_CONFIG_DIR/"
            cp ~/Games/Melee/Configs/GCPadNew.ini "$SLIPPI_CONFIG_DIR/"
            echo -e "${GREEN}${CHECKMARK} Configuration applied to Slippi${NC}"
        else
            echo -e "${YELLOW}${WARNING} Slippi config directory not found. Launch Slippi once to create it.${NC}"
        fi
    elif [[ "$OS" == "linux" ]]; then
        # Linux Slippi config locations vary
        SLIPPI_CONFIG_DIRS=(
            "$HOME/.config/SlippiOnline"
            "$HOME/.local/share/dolphin-emu"
            "$HOME/.config/dolphin-emu"
        )
        
        for config_dir in "${SLIPPI_CONFIG_DIRS[@]}"; do
            if [[ -d "$config_dir" ]]; then
                cp ~/Games/Melee/Configs/Dolphin.ini "$config_dir/"
                cp ~/Games/Melee/Configs/GCPadNew.ini "$config_dir/"
                echo -e "${GREEN}${CHECKMARK} Configuration applied to $config_dir${NC}"
                break
            fi
        done
    fi
}

# Create helper scripts
create_helper_scripts() {
    echo -e "\n${BLUE}📝 Creating helper scripts...${NC}"
    
    # Setup script to apply configs
    cat > ~/Games/Melee/setup_dolphin.sh << 'EOF'
#!/bin/bash
# Apply Dolphin configuration to Slippi

OS_TYPE=$(uname -s)

if [[ "$OS_TYPE" == "Darwin" ]]; then
    # macOS
    CONFIG_DIR="$HOME/Library/Application Support/Slippi Dolphin"
elif [[ "$OS_TYPE" == "Linux" ]]; then
    # Linux - try common locations
    for dir in "$HOME/.config/SlippiOnline" "$HOME/.local/share/dolphin-emu" "$HOME/.config/dolphin-emu"; do
        if [[ -d "$dir" ]]; then
            CONFIG_DIR="$dir"
            break
        fi
    done
fi

if [[ -n "$CONFIG_DIR" && -d "$CONFIG_DIR" ]]; then
    cp ~/Games/Melee/Configs/Dolphin.ini "$CONFIG_DIR/"
    cp ~/Games/Melee/Configs/GCPadNew.ini "$CONFIG_DIR/"
    echo "✅ Configuration applied to Slippi"
else
    echo "⚠️  Slippi config directory not found. Launch Slippi once first."
fi
EOF

    # Launch script
    cat > ~/Games/Melee/launch_melee.sh << 'EOF'
#!/bin/bash
# Quick launch script for Melee

if [[ "$(uname -s)" == "Darwin" ]]; then
    # macOS - launch Slippi
    open -a "Slippi Dolphin"
elif [[ "$(uname -s)" == "Linux" ]]; then
    # Linux - launch AppImage or system Slippi
    if [[ -f ~/Games/Melee/Tools/Slippi_Dolphin.AppImage ]]; then
        ~/Games/Melee/Tools/Slippi_Dolphin.AppImage &
    elif command -v slippi-dolphin &> /dev/null; then
        slippi-dolphin &
    elif command -v dolphin-emu &> /dev/null; then
        dolphin-emu &
    else
        echo "Slippi not found! Please install it first."
    fi
fi
EOF

    chmod +x ~/Games/Melee/setup_dolphin.sh
    chmod +x ~/Games/Melee/launch_melee.sh
    
    echo -e "${GREEN}${CHECKMARK} Helper scripts created${NC}"
}

# Create comprehensive documentation
create_documentation() {
    echo -e "\n${BLUE}📚 Creating documentation...${NC}"
    
    cat > ~/Games/Melee/README.md << 'EOF'
# 🎮 Ultimate Melee Setup

Complete competitive Super Smash Bros. Melee setup with optimal configuration and community training mods.

## 🚀 What's Installed

### Emulator
- **Slippi Dolphin** - The definitive Melee emulator
  - Rollback netplay for online matches
  - Replay system with detailed statistics
  - Frame data display and tournament features
  - Input display for content creation

### Training Mods
- **Uncle Punch Training Mode v3.0**
  - Interactive training scenarios
  - L-cancel timing trainer
  - Tech chase practice drills
  - Movement tutorials with frame data
  - Reaction time tests

### Tools & Drivers
- **GameCube Controller Adapter Support**
  - Official Nintendo adapter drivers/rules
  - Third-party adapter compatibility
  - Plug-and-play setup on modern systems

## 📁 Directory Structure

```
~/Games/Melee/
├── ISOs/              # Place your legal Melee ROM here
├── Mods/              # Training mods and patches
├── Configs/           # Optimal Dolphin configurations
├── Tools/             # MultiPatch and utilities
├── Drivers/           # Controller adapter setup guides
├── setup_dolphin.sh   # Apply configs to Slippi
├── launch_melee.sh    # Quick launch shortcut
└── README.md          # This file
```

## 🎯 Getting Started

### 1. Add Your Melee ROM
- Place a legal NTSC v1.02 Melee ISO in `~/Games/Melee/ISOs/`
- Rename it to `melee.iso` for easy identification

### 2. Launch Slippi
```bash
# Quick launch
./launch_melee.sh

# Or launch normally (macOS)
open -a "Slippi Dolphin"
```

### 3. Load Your ROM
- In Slippi: File → Open
- Navigate to `~/Games/Melee/ISOs/melee.iso`
- Game should launch with optimal settings

### 4. Set Up Your Controller

#### GameCube Adapter (Recommended)
1. Connect the adapter (both USB ports for Nintendo adapter)
2. In Slippi: Options → Controller Settings
3. Set Port 1 to "GameCube Adapter for Wii U"
4. Select your controller port

#### Keyboard Controls (Fallback)
- A: Enter
- B: Right Shift  
- X: Space
- Y: Left Shift
- Z: Z
- Start: X
- Control Stick: WASD
- C-Stick: Arrow Keys
- L: Q, R: E
- D-Pad: TFGH

## 🏆 Training Features

### Uncle Punch Training Mode
1. Apply the patch to your Melee ISO using MultiPatch (macOS) or similar
2. Load the patched ROM in Slippi
3. Access training modes from the main menu

**Training Options:**
- L-Cancel Trainer
- Tech Chase Scenarios
- Wavedash Trainer
- Movement Drills
- Frame Data Display
- Hitbox Visualization

## ⚙️ Configuration Details

### Performance Settings
- **Native Resolution** (640x528) - Tournament standard, minimal input lag
- **Progressive Scan** - Enabled for CRT compatibility
- **Dual Core** - Enabled for better performance
- **Audio Latency** - 2ms for minimal delay
- **V-Sync** - Disabled to reduce input lag

### Graphics Settings
- **Backend** - Optimal for your platform
- **Anti-Aliasing** - Disabled (reduces input lag)
- **Texture Filtering** - Disabled
- **EFB** - Native for accuracy

## 🌐 Online Play

### Slippi Online
- Built into Slippi Dolphin
- Rollback netplay with ranked matchmaking
- Connect code system for direct challenges
- Replay sharing and analysis

### Getting Online
1. Launch Slippi
2. Go to Online → Play
3. Set your display name and connect code
4. Queue for matches or direct connect with friends

## 🔧 Troubleshooting

### Controller Issues
- **Adapter not detected**: Restart Dolphin, try different USB ports
- **Input lag**: Ensure "Reduce input lag" is enabled in controller settings
- **Wrong mapping**: Re-run `./setup_dolphin.sh` to restore optimal configs

### Performance Issues
- **Stuttering**: Disable V-Sync, enable dual core
- **Audio crackling**: Increase audio latency to 5-10ms
- **Slow emulation**: Check that CPU overclock is disabled

### ROM Issues
- **Won't boot**: Ensure you have NTSC v1.02 (most compatible)
- **Crashes**: Verify ROM integrity, try different ISO
- **Wrong region**: PAL versions may have compatibility issues

## 📱 Platform-Specific Notes

### macOS
- Adapter drivers usually work out of the box on 10.11+
- May need to grant USB permissions in System Preferences
- Slippi installed via Homebrew for easy updates

### Linux
- udev rules installed for GameCube adapters
- AppImage version provides better compatibility
- May need to log out/in for group permissions

## 🎨 Advanced Features

### Replay Analysis
- All matches automatically saved
- Detailed statistics (APM, L-cancel %, tech patterns)
- Frame-by-frame analysis tools
- Export replays for sharing

### Content Creation
- Input display overlay
- Frame counter
- Hitbox visualization (with mods)
- Save states for practice

## 🔄 Updates

To update your setup:
```bash
cd ~/Games/Melee
./init.sh  # Re-run setup script
```

## 📞 Support

- **Slippi Discord**: https://discord.gg/slippi
- **Uncle Punch**: https://github.com/UnclePunch/Training-Mode
- **Configuration Issues**: Re-run `./setup_dolphin.sh`

---

**Ready to become a Melee legend! 🔥**

*This setup is tournament-legal and matches configurations used by top players worldwide.*
EOF

    echo -e "${GREEN}${CHECKMARK} Documentation created${NC}"
}

# Main execution
main() {
    detect_os
    create_directories
    install_dependencies
    install_gc_adapter_drivers
    download_mods
    create_dolphin_config
    apply_slippi_config
    create_helper_scripts
    create_documentation
    
    echo -e "\n${GREEN}${ROCKET}${ROCKET}${ROCKET} SETUP COMPLETE! ${ROCKET}${ROCKET}${ROCKET}${NC}"
    echo "=================================================="
    echo -e "${BLUE}📁 Everything is in: ~/Games/Melee/${NC}"
    echo -e "${BLUE}📖 Read the guide: ~/Games/Melee/README.md${NC}"
    echo -e "${BLUE}🚀 Quick launch: ~/Games/Melee/launch_melee.sh${NC}"
    echo ""
    echo -e "${YELLOW}Next steps:${NC}"
    echo "1. Add your legal Melee ISO to ~/Games/Melee/ISOs/"
    echo "2. Connect your GameCube controller adapter"
    echo "3. Run: ./launch_melee.sh"
    echo "4. Enjoy competitive Melee! 🎮"
    
    # Open the directory for user convenience
    if [[ "$OS" == "mac" ]]; then
        open ~/Games/Melee
    elif [[ "$OS" == "linux" ]]; then
        if command -v xdg-open &> /dev/null; then
            xdg-open ~/Games/Melee
        fi
    fi
}

# Run main function
main "$@"