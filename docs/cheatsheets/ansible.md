# Ansible cheatsheet

## Ad-hoc (chạy 1 module nhanh)
```bash
ansible all -i inventory -m ping                 # kiểm tra kết nối
ansible web -i inventory -m setup                # xem facts
ansible all -i inventory -m command -a "uptime"
ansible all -i inventory -m apt -a "name=nginx state=present" -b   # -b = become (sudo)
```

## Playbook
```bash
ansible-playbook -i inventory site.yml --syntax-check   # kiểm cú pháp
ansible-playbook -i inventory site.yml --check --diff   # DRY-RUN + xem thay đổi
ansible-playbook -i inventory site.yml                  # chạy thật
ansible-playbook -i inventory site.yml --tags web       # chỉ task có tag
ansible-playbook -i inventory site.yml --skip-tags db
ansible-playbook -i inventory site.yml --limit 'web[0]' # giới hạn host
ansible-playbook -i inventory site.yml --start-at-task "Configure nginx"
ansible-playbook -i inventory site.yml -e "version=1.2" # extra-vars (ưu tiên cao nhất)
ansible-playbook -i inventory site.yml -vvv             # verbose để debug
```

## Inventory & biến
```bash
ansible-inventory -i inventory --list             # xem inventory parsed
ansible-inventory -i inventory --graph
ansible all -i inventory -m debug -a "var=hostvars[inventory_hostname]"
```

## Roles & collections
```bash
ansible-galaxy role init myrole                   # scaffold role
ansible-galaxy install -r requirements.yml        # cài role/collection phụ thuộc
ansible-galaxy collection install community.general
```

## Vault (secrets)
```bash
ansible-vault create  secrets.yml
ansible-vault edit    secrets.yml
ansible-vault encrypt vars.yml
ansible-vault decrypt vars.yml
ansible-vault view    secrets.yml
ansible-playbook site.yml --ask-vault-pass
ansible-playbook site.yml --vault-password-file .vault_pass   # .vault_pass đã .gitignore
```

## Lint & test
```bash
ansible-lint playbook.yml
molecule test            # tạo VM/container tạm, chạy role, kiểm idempotency
```

## Mẹo
- Luôn `--check --diff` trước khi chạy thật trên prod.
- `serial: 2` trong play → rolling update từng 2 host (tránh downtime toàn bộ).
- `command`/`shell` KHÔNG idempotent → dùng `creates=`, `removes=`, hoặc `when:`.
