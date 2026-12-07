.PHONY: install server docker validate test clean

install:
	@./setup_full.sh

server:
	@./setup_full.sh --minimal

docker:
	@./setup_docker.sh

validate:
	@echo "==> Validating dotfile symlinks..."
	@for check in "${HOME}/.zshrc:zsh" "${HOME}/.tmux.conf:tmux" "${HOME}/.config/git:git" "${HOME}/.ssh/config:ssh" "${HOME}/.config/nvim:nvim"; do \
		target=$$(echo $$check | cut -d: -f1); \
		name=$$(echo $$check | cut -d: -f2); \
		if [ -L "$$target" ]; then \
			echo "  ✓ $$name ($$target)"; \
		elif [ -e "$$target" ]; then \
			echo "  ⚠ $$name ($$target exists but not symlinked)"; \
		else \
			echo "  ✗ $$name ($$target missing)"; \
		fi; \
	done

test:
	@echo "==> Running shellcheck on setup scripts..."
	@shellcheck setup_full.sh setup_docker.sh

clean:
	@echo "==> Removing all dotfile symlinks..."
	@for program in nvim zsh ssh git kitty tmux lazygit; do \
		if [ -d "$$program" ]; then \
			stow -v --target="$$HOME" -D "$$program" 2>/dev/null || true; \
		fi \
	done
	@echo "Done. Original dotfiles (if any) are in backups/"
