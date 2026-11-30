import os

def similarity(s1, s2):
    n = 0
    while n < len(s1) and n < len(s2) and s1[n] == s2[n]: n += 1
    return n

def insert_new_parameter(inf, after, param, threshold2):
    threshold1 = len(after)
    inf2 = list(inf.split('\n'))
    for i, s in enumerate(inf2):
        if similarity(s, after) >= threshold1:
            if similarity(inf2[i+1], param) >= threshold2:
                return '\n'.join(inf2)
            inf2.insert(i+1, param)
            return '\n'.join(inf2)
    print(f'Failed to find {after} for {param}')
    return '\n'.join(inf2)

def change_default_value(inf, param, value, is_slider):
    threshold = len(param)
    inf2 = list(inf.split('\n'))
    for i, s in enumerate(inf2):
        if similarity(s, param) >= threshold:
            if not is_slider:
                inf2[i] = s.split('=')[0] + f'= {value}'
            else:
                inf2[i] = s.split(',')[0] + f', {value},' + ','.join(s.split(',')[2:])
            return '\n'.join(inf2)
    print(f'Failed to find {param}')
    return '\n'.join(inf2)

def remove_parameter(inf, param):
    threshold = len(param)
    inf2 = list(inf.split('\n'))
    for i, s in enumerate(inf2):
        if similarity(s, param) >= threshold:
            inf2.pop(i)
            return '\n'.join(inf2)
    print(f'Failed to find {param}')
    return '\n'.join(inf2)

def change_min_or_max_slider_value(inf, param, value, is_max):
    threshold = len(param)
    inf2 = list(inf.split('\n'))
    for i, s in enumerate(inf2):
        if similarity(s, param) >= threshold:
            if not is_max:
                inf2[i] = ','.join(s.split(',')[:2]) + f', {value},' + s.split(',')[-1]
            else:
                inf2[i] = ','.join(s.split(',')[:-1]) + f', {value})$'
            return '\n'.join(inf2)
    print(f'Failed to find {param}')
    return '\n'.join(inf2)

def edit_comment(inf, param, val):
    threshold = len(param)
    inf2 = list(inf.split('\n'))
    for i, s in enumerate(inf2):
        if similarity(s, param) >= threshold:
            if '--' in s:
                inf2[i] = s.split('--')[0] + f'-- {val}'
                return '\n'.join(inf2)
            else:
                inf2[i] = f'{s} -- {val}'
                return '\n'.join(inf2)
    print(f'Failed to find {param}')
    return '\n'.join(inf2)

with open('TREES.lua', 'r', encoding='utf-8') as f:
    code=f.read()
code = code[code.index('-- Code begins here'):].replace('enable_vertical_branches_generate_leaves_only', 'enable_leaves_only_on_vertical_branches')

files = list(map(lambda x: 'presets/' + x, os.listdir('presets'))) + (["TREES.txt"] if "TREES.txt" in os.listdir() else [])
for file_name in files:
    with open(file_name, 'r', encoding='utf-8') as f:
        inf = f.read()

        #v4.0.1
        inf = inf.replace('enable_vertical_branches_generate_leaves_only', 'enable_leaves_only_on_vertical_branches')

        #v4.1.0
        inf = insert_new_parameter(inf, 'leaves["algorithm"]', 'leaves["spawn_density"] = 100', len('leaves["spawn_density"]'))
        inf = change_min_or_max_slider_value(inf, 'trunk["min_height"]', 90, True)
        inf = change_min_or_max_slider_value(inf, 'trunk["max_height"]', 90, True)
        inf = edit_comment(inf, 'leaves["algorithm"]', '  1 - 8')
        if 'leaves["algo7_width"]' not in inf: inf = insert_new_parameter(inf, 'branches["vertical_branches_blocks"]', 'leaves["algo7_width"] = 1', len('leaves["algo7_width"]'))
        inf = inf.replace('\n\nleaves["algo7_width"]', '\nleaves["algo7_width"]', 1).replace('\nleaves["algo7_width"]', '\n\nleaves["algo7_width"]', 1)
        inf = insert_new_parameter(inf, 'leaves["algo7_width"]', 'leaves["algo8_count"] = {4, 6}', len('leaves["algo8_count"]'))
        inf = insert_new_parameter(inf, 'leaves["algo8_count"]', 'leaves["algo8_tilt_coef"] = {1.0, 1.0}', len('leaves["algo8_tilt_coef"]'))
        inf = change_default_value(inf, 'branches["gradient_mode"]', 1, False)
        inf = remove_parameter(inf, 'trunk["gradient_mode"]')
        inf = edit_comment(inf, 'branches["gradient_mode"]', '  1 - 2')
        inf = edit_comment(inf, 'branches["algorithm"]', '  1 - 3')
        inf = insert_new_parameter(inf, 'branches["max_height_coef"]', 'branches["enable_stabilization"] = 1',
                                   len('branches["max_height_coef"]'))
        inf = insert_new_parameter(inf, '$once$', 'local function linear_gradient(t, n) if n == nil then n = 2 end local r = {}; for i = 1, #t-1 do for j = 1, n do local rt = {}; for k = 1, n do table.insert(rt, t[i]); end for k = n, n-j+2, -1 do rt[k] = t[i+1]; end table.insert(r, rt); end end table.insert(r, t[#t]); return r; end', len('$once$'))
        #inf = insert_new_parameter(inf, 'leaves["start_x%"]', 'leaves["inner_sphere%"] = 0')

        # tinf = inf.split('\n')
        # for till, s in enumerate(tinf):
        #     if 'oriented_blocks' in s: break
        # inf = '\n'.join(tinf[:3] + [i.replace('}', '}}').replace('{', '{{').replace('{{}}', '{}') for i in tinf[3:till]] + tinf[till:])

    with open(file_name, 'w', encoding='utf-8') as f:
        f.write(inf[:inf.index('-- Code begins here')] + code)

