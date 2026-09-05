import re

file_path = 'rwnx_main.c'
with open(file_path, 'r') as f:
    content = f.read()

def replace_signature(content, func_name, old_param, new_param, body_insert):
    pattern = r'(static int ' + func_name + r'\s*\(\s*struct wiphy \*wiphy,\s*)' + re.escape(old_param) + r'(.*?\{)'
    
    def repl(m):
        sig_start = m.group(1)
        sig_rest = m.group(2)
        return f"{sig_start}\n#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 7, 0)\n    {new_param}{sig_rest}\n#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 7, 0)\n    {body_insert}\n#endif\n#else\n    {old_param}{sig_rest}\n#endif"
    
    return re.sub(pattern, repl, content, flags=re.DOTALL)

# 1. Signatury: add_key, get_key, del_key, set_default_mgmt_key
funcs1 = ['rwnx_cfg80211_add_key', 'rwnx_cfg80211_get_key', 'rwnx_cfg80211_del_key', 'rwnx_cfg80211_set_default_mgmt_key']
for func in funcs1:
    content = replace_signature(content, func, 'struct net_device *netdev,', 'struct wireless_dev *wdev,', 'struct net_device *netdev = wdev->netdev;')

# 2. Signatury: add_station, del_station_compat, change_station, get_station, dump_station
funcs2 = ['rwnx_cfg80211_add_station', 'rwnx_cfg80211_del_station_compat', 'rwnx_cfg80211_change_station', 'rwnx_cfg80211_get_station', 'rwnx_cfg80211_dump_station']
for func in funcs2:
    content = replace_signature(content, func, 'struct net_device *dev,', 'struct wireless_dev *wdev,', 'struct net_device *dev = wdev->netdev;')

# 3. Změna remain_on_channel - podpis funkce
pattern_roc = r'(unsigned int duration, u64 \*cookie\))'
repl_roc = r'''unsigned int duration,
#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 7, 0)
                                u64 *cookie, const u8 *rx_addr)
#else
                                u64 *cookie)
#endif'''
content = re.sub(pattern_roc, repl_roc, content)

# 4. Interní volání rwnx_cfg80211_add_key
content = content.replace('rwnx_cfg80211_add_key(wiphy, dev,', 
'''#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 7, 0)
        rwnx_cfg80211_add_key(wiphy, &rwnx_vif->wdev,
#else
        rwnx_cfg80211_add_key(wiphy, dev,
#endif
''')

# 5. Interní volání rwnx_cfg80211_del_station_compat
content = content.replace('rwnx_cfg80211_del_station_compat(wiphy, dev, NULL);',
'''#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 7, 0)
        rwnx_cfg80211_del_station_compat(wiphy, &rwnx_vif->wdev, NULL);
#else
        rwnx_cfg80211_del_station_compat(wiphy, dev, NULL);
#endif''')

# 6. Interní volání remain_on_channel
content = content.replace('30, &cookie);',
'''#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 7, 0)
                                                30, &cookie, NULL);
#else
                                                30, &cookie);
#endif''')

# 7. cfg80211_new_sta a cfg80211_del_sta volání API jádra
content = content.replace('cfg80211_new_sta(rwnx_vif->ndev, sta->mac_addr, &sinfo, GFP_KERNEL);',
'''#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 7, 0)
                cfg80211_new_sta(&rwnx_vif->wdev, sta->mac_addr, &sinfo, GFP_KERNEL);
#else
                cfg80211_new_sta(rwnx_vif->ndev, sta->mac_addr, &sinfo, GFP_KERNEL);
#endif''')

content = content.replace('cfg80211_del_sta(rwnx_vif->ndev, cur->mac_addr, GFP_KERNEL);',
'''#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 7, 0)
                        cfg80211_del_sta(&rwnx_vif->wdev, cur->mac_addr, GFP_KERNEL);
#else
                        cfg80211_del_sta(rwnx_vif->ndev, cur->mac_addr, GFP_KERNEL);
#endif''')


with open(file_path, 'w') as f:
    f.write(content)

print("Patch 2 applied to rwnx_main.c")
