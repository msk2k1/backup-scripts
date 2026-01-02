import os, subprocess, argparse, sys, datetime, json, platform

######### Prerequisites #########

try:
    ### get commandline arguments ###

    parser = argparse.ArgumentParser(prog='comptool', description='A platform-agnostic tool for comparing an internal drive to an external copy.')
    parser.add_argument('folders',              help='Paths to items to compare.',          nargs='+')
    parser.add_argument('-c', '--config',       help="Path to configuration file to use.",  default=os.path.join(os.path.dirname(os.path.realpath(__file__)), "comptool-config.json"))
    parser.add_argument('-n', '--no-log',       help='Disable logging to output file.',     action='store_true')
    ARGS = parser.parse_args()

    ### read config file into local constants ###

    assert os.path.exists(ARGS.config), f"Configuration file not found: {ARGS.config}"
    with open(ARGS.config, 'r') as file: config = json.load(file)
    our_section = platform.node()
    assert our_section in config, f"Configuration for {our_section} (this computer's name) not found in config file: {ARGS.config}"

    LEFT_ROOT = config[our_section]['left']
    RITE_ROOT = config[our_section]['rite']
    LOG_FILE = None if ARGS.no_log else config[our_section]['logfile']
    IGNORES = config[our_section]['ignores'].split(',') if 'ignores' in config[our_section] else []
    WINMERGE_INSTALL = config[our_section]['winmerge']

    print(f"Using configuration \"{our_section}\" from {ARGS.config}")

except Exception as e:
    print(f"{type(e).__name__}: {e}")
    sys.exit(2)

######### Functions #########

def choice(prompt: str):
    print(prompt, end=' ')
    while True:
        r = input()
        if r.upper() == 'Y': return True
        elif r.upper() == 'N': return False
        else: print('Please respond with "y" or "n":', end=' ')

# Given a folder path in one of the roots, resolve and affirm the paths in both roots.
def get_comparees(given_path: str):
    
    # Detect which root the given folder is from; extract just the "item to compare" without the root.
    full_given_path = os.path.realpath(given_path)
    if   full_given_path.startswith(LEFT_ROOT): item_to_compare = full_given_path[len(LEFT_ROOT):]
    elif full_given_path.startswith(RITE_ROOT): item_to_compare = full_given_path[len(RITE_ROOT):]
    else: raise Exception(f"Given subfolder must be in one of these folders: {LEFT_ROOT} or {RITE_ROOT}")

    # Append "item to compare" to each root to get full paths
    left_item = os.path.join(LEFT_ROOT, item_to_compare)
    rite_item = os.path.join(RITE_ROOT, item_to_compare)
    assert os.path.exists(left_item), f"Item does not exist: {left_item}"
    assert os.path.exists(rite_item), f"Item does not exist: {rite_item}"
    
    print(f"\nWill compare:\n{left_item}\n{rite_item}\n")
    
    return {'left':left_item, 'rite':rite_item, 'comparing':item_to_compare}

# run diff for a quick comparison. if different, ask to run meld. in any case, prompt to try again.
def unix_compare(left_path: str, rite_path: str):
    while True:
        # create exclude arguments
        diff_ignores = []
        for item in IGNORES: 
            parsed = item.replace('\\','').replace(' ',r'\ ')
            diff_ignores.append("-x"); 
            diff_ignores.append(parsed)
        
        # run diff
        diff_args = ["diff", "-rq"] + diff_ignores + [left_path, rite_path]
        p = subprocess.run(diff_args)
        if p.returncode == 0:
            print("Items are identical between copies.")
            break
        elif p.returncode == 1:
            if choice("\nItems have differences as described above.\nOpen meld to investigate? (y/n):"): 
                # meld runs with sudo permissions to avoid permission errors trying to delete files
                p = subprocess.run(["sudo", "meld", left_path, rite_path])
        else: raise Exception("diff failed; see above.") # diff will have printed detailed error

        # try again
        if not choice("Rerun comparison?"): break

# open winmerge to perform file comparison.
def windows_compare(left_path: str, rite_path: str):
    print("Calling WinMerge...")
    win_ignores = ''.join(f"!{item};" for item in IGNORES).replace('\\\\','\\')
    subprocess.run([f"{WINMERGE_INSTALL}", left_path, rite_path, "/f", f"{win_ignores}"])

######### Main Execution #########

try:

    for entry in ARGS.folders:
        folders = get_comparees(entry)
        if not choice("Press y to start, or n to cancel..."): sys.exit(0)
        if os.name == 'nt':     windows_compare(folders['left'], folders['rite'])
        if os.name == 'posix':  unix_compare(folders['left'], folders['rite'])

        if (LOG_FILE is not None) and os.path.exists(LOG_FILE): 
            with open(LOG_FILE, 'a') as file: 
                file.write(f"{datetime.datetime.now().strftime('%Y-%m-%d %H:%M')} ({platform.node()})  {'\\' if os.name == 'nt' else '/'}{folders['comparing']}\n")

except Exception as e: 
    print(f"Error during comparison: {e}")
    sys.exit(1)

else: sys.exit(0)