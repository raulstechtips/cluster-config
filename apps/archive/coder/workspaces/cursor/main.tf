terraform {
  required_providers {
    coder = {
      source = "coder/coder"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "2.38.0"
    }
  }
}

provider "coder" {
}

variable "use_kubeconfig" {
  type        = bool
  description = <<-EOF
  Use host kubeconfig? (true/false)

  Set this to false if the Coder host is itself running as a Pod on the same
  Kubernetes cluster as you are deploying workspaces to.

  Set this to true if the Coder host is running outside the Kubernetes cluster
  for workspaces.  A valid "~/.kube/config" must be present on the Coder host.
  EOF
  default     = false
}

variable "namespace" {
  type        = string
  description = "The Kubernetes namespace to create workspaces in (must exist prior to creating workspaces). If the Coder host is itself running as a Pod on the same Kubernetes cluster as you are deploying workspaces to, set this to the same namespace."
}

data "coder_parameter" "cpu" {
  name         = "cpu"
  display_name = "CPU"
  description  = "The number of CPU cores in (m)"
  default      = "500"
  icon         = "/icon/memory.svg"
  mutable      = true
  option {
    name  = "500m"
    value = "500"
  }
  option {
    name  = "1000m"
    value = "1000"
  }
}

data "coder_parameter" "memory" {
  name         = "memory"
  display_name = "Memory"
  description  = "The amount of memory in MB"
  default      = "1024"
  icon         = "/icon/memory.svg"
  mutable      = true
  option {
    name  = "1024Mi"
    value = "1024"
  }
  option {
    name  = "2048Mi"
    value = "2048"
  }
  option {
    name  = "4096Mi"
    value = "4096"
  }
  option {
    name  = "8192Mi"
    value = "8192"
  }
}

data "coder_parameter" "home_disk_size" {
  name         = "home_disk_size"
  display_name = "Home disk size"
  description  = "The size of the home disk in GB"
  default      = "10"
  type         = "number"
  icon         = "/emojis/1f4be.png"
  mutable      = false
  validation {
    min = 1
    max = 10
  }
  option {
    name  = "5Gi"
    value = "5"
  }
  option {
    name  = "10Gi"
    value = "10"
  }
}

provider "kubernetes" {
  # Authenticate via ~/.kube/config or a Coder-specific ServiceAccount, depending on admin preferences
  config_path = var.use_kubeconfig == true ? "~/.kube/config" : null
}

data "coder_external_auth" "github" {
   id = "coder-raulstechtips-github"
}

data "coder_workspace" "me" {}
data "coder_workspace_owner" "me" {}

resource "coder_agent" "main" {
  os             = "linux"
  arch           = "amd64"
  startup_script = templatefile("${path.module}/startup_script.tpl", {
    setup_workspace   = templatefile("${path.module}/setup_workspace.tpl", {})
    setup_uv          = templatefile("${path.module}/setup_uv.tpl", {})
    setup_code_server = templatefile("${path.module}/setup_code_server.tpl", {})
  })

  # The following metadata blocks are optional. They are used to display
  # information about your workspace in the dashboard. You can remove them
  # if you don't want to display any information.
  # For basic resources, you can use the `coder stat` command.
  # If you need more control, you can write your own script.
  metadata {
    display_name = "CPU Usage"
    key          = "0_cpu_usage"
    script       = "coder stat cpu"
    interval     = 10
    timeout      = 1
  }

  metadata {
    display_name = "RAM Usage"
    key          = "1_ram_usage"
    script       = "coder stat mem"
    interval     = 10
    timeout      = 1
  }

  metadata {
    display_name = "Home Disk"
    key          = "3_home_disk"
    script       = "coder stat disk --path $${HOME}"
    interval     = 60
    timeout      = 1
  }

  metadata {
    display_name = "CPU Usage (Host)"
    key          = "4_cpu_usage_host"
    script       = "coder stat cpu --host"
    interval     = 10
    timeout      = 1
  }

  metadata {
    display_name = "Memory Usage (Host)"
    key          = "5_mem_usage_host"
    script       = "coder stat mem --host"
    interval     = 10
    timeout      = 1
  }

  metadata {
    display_name = "Load Average (Host)"
    key          = "6_load_host"
    # get load avg scaled by number of cores
    script   = <<EOT
      echo "`cat /proc/loadavg | awk '{ print $1 }'` `nproc`" | awk '{ printf "%0.2f", $1/$2 }'
    EOT
    interval = 60
    timeout  = 1
  }
}


# Cursor IDE
module "cursor" {
  source   = "registry.coder.com/modules/cursor/coder"
  agent_id = coder_agent.main.id
  folder   = "/home/coder/workspace"
}

# module "tmux" {
#   source        = "registry.coder.com/anomaly/tmux/coder"
#   version       = "1.0.4"
#   agent_id      = coder_agent.main.id
#   save_interval = 1                         # Optional: save interval in minutes
#   # sessions      = ["default", "dev", "ops"] # Optional: list of tmux sessions
#   tmux_config   = <<EOT
#     # Set vi key bindings mode
#     set -g mode-keys vi
#     set -g status-keys vi

#     # Set new panes to open in current directory
#     bind c new-window -c "#{pane_current_path}"
#     bind '"' split-window -c "#{pane_current_path}"
#     bind % split-window -h -c "#{pane_current_path}"

#     # List of plugins
#     set -g @plugin 'tmux-plugins/tpm'
#     set -g @plugin 'tmux-plugins/tmux-sensible'
#     set -g @plugin 'dracula/tmux'
#     set -g @plugin 'tmux-plugins/tmux-resurrect'
#     set -g @plugin 'tmux-plugins/tmux-continuum'

#     # Config Dracula Theme
#     set -g @dracula-show-fahrenheit false
#     set -g @dracula-show-powerline true
#     set -g @dracula-show-network false
#     set -g @dracula-show-left-icon session
#     set -g @dracula-cpu-usage true
#     set -g @dracula-ram-usage true
#     set -g @dracula-day-month true
#     set -g @dracula-military-time true
#     set -g @dracula-show-flags true 

#     # Set 256 colors
#     set -s default-terminal 'tmux-256color'

#     # switch panes using Alt-arrow without prefix
#     bind -n M-Left select-pane -L
#     bind -n M-Right select-pane -R
#     bind -n M-Up select-pane -U
#     bind -n M-Down select-pane -D

#     # swap windows with shift+arrow with prefix
#     bind-key S-Left swap-window -t -1
#     bind-key S-Right swap-window -t +1

#     # copy from tmux to clipboard
#     bind-key -T copy-mode-vi y send-keys -X copy-pipe "xclip -r" \; display-message "Copied to selection"
#     bind-key -T copy-mode-vi Y send-keys -X copy-pipe "xclip -r -selection clipboard" \; display-message "Copied to clipboard"
#     bind-key C-p run-shell "xclip -o | tmux load-buffer - && tmux paste-buffer"

#     # turn mouse on
#     set -g mouse on
#     # restore vim sessions
#     set -g @resurrect-strategy-vim 'session'
#     # restore neovim sessions
#     set -g @resurrect-strategy-nvim 'session'
#     # restore panes
#     set -g @resurrect-capture-pane-contents 'on'
#     # restore last saved environment (automatically)
#     set -g @continuum-restore 'on'

#     # reload config file (change file location to your the tmux.conf you want to use)
#     bind r source-file ~/.tmux.conf

#     # Other examples:
#     # set -g @plugin 'github_username/plugin_name'
#     # set -g @plugin 'git@github.com:user/plugin'
#     # set -g @plugin 'git@bitbucket.com:user/plugin'

#     # Initialize TMUX plugin manager (keep this line at the very bottom of tmux.conf)
#     run '~/.tmux/plugins/tpm/tpm'
#   EOT
#   order         = 1                         # Optional: UI order
#   group         = "Terminal"                # Optional: UI group
#   icon          = "/icon/tmux.svg"          # Optional: app icon
# }

# code-server
resource "coder_app" "code-server" {
  agent_id     = coder_agent.main.id
  slug         = "code-server"
  display_name = "code-server"
  icon         = "/icon/code.svg"
  url          = "http://localhost:13337?folder=/home/coder/workspace"
  subdomain    = false
  share        = "owner"

  healthcheck {
    url       = "http://localhost:13337/healthz"
    interval  = 3
    threshold = 10
  }
}

resource "coder_app" "tmux_sessions" {

  agent_id     = coder_agent.main.id
  slug         = "tmux"
  display_name = "tmux"
  icon         = "/icon/tmux.svg"
  depends_on   = [coder_app.code-server]
  command      = templatefile("${path.module}/tmux_startup_script.tpl", {})

}

# Dotfiles module - automatically clones repo and runs install.sh
# module "dotfiles" {
#   count                = data.coder_workspace.me.start_count
#   source               = "registry.coder.com/coder/dotfiles/coder"
#   version              = "1.2.3"
#   agent_id             = coder_agent.main.id
#   default_dotfiles_uri = "https://github.com/raulstechtips/oh-my-zsh-dev-env"
# }

# resource "kubernetes_config_map" "zsh_config" {
#   metadata {
#     name      = "coder-${data.coder_workspace.me.id}-zsh-config"
#     namespace = var.namespace
#     labels = {
#       "app.kubernetes.io/name"     = "coder-zsh-config"
#       "app.kubernetes.io/instance" = "coder-zsh-config-${data.coder_workspace.me.id}"
#       "app.kubernetes.io/part-of"  = "coder"
#       "com.coder.resource"         = "true"
#       "com.coder.workspace.id"     = data.coder_workspace.me.id
#       "com.coder.workspace.name"   = data.coder_workspace.me.name
#       "com.coder.user.id"          = data.coder_workspace_owner.me.id
#       "com.coder.user.username"    = data.coder_workspace_owner.me.name
#     }
#   }

#   data = {
#     ".zshrc"    = file("${path.module}/zshrc.sh")
#     ".p10k.zsh" = file("${path.module}/p10k.sh")
#   }
# }

resource "kubernetes_persistent_volume_claim" "home" {
  metadata {
    name      = "coder-${data.coder_workspace.me.id}-home"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name"     = "coder-pvc"
      "app.kubernetes.io/instance" = "coder-pvc-${data.coder_workspace.me.id}"
      "app.kubernetes.io/part-of"  = "coder"
      //Coder-specific labels.
      "com.coder.resource"       = "true"
      "com.coder.workspace.id"   = data.coder_workspace.me.id
      "com.coder.workspace.name" = data.coder_workspace.me.name
      "com.coder.user.id"        = data.coder_workspace_owner.me.id
      "com.coder.user.username"  = data.coder_workspace_owner.me.name
    }
    annotations = {
      "com.coder.user.email" = data.coder_workspace_owner.me.email
    }
  }
  wait_until_bound = false
  spec {
    access_modes = ["ReadWriteOnce"]
    resources {
      requests = {
        storage = "${data.coder_parameter.home_disk_size.value}Gi"
      }
    }
    storage_class_name = "longhorn-default-storage-class"
  }
}

resource "kubernetes_deployment" "main" {
  count = data.coder_workspace.me.start_count
  depends_on = [
    kubernetes_persistent_volume_claim.home,
    # kubernetes_config_map.zsh_config
  ]
  wait_for_rollout = false
  metadata {
    name      = "coder-${data.coder_workspace.me.id}"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name"     = "coder-workspace"
      "app.kubernetes.io/instance" = "coder-workspace-${data.coder_workspace.me.id}"
      "app.kubernetes.io/part-of"  = "coder"
      "com.coder.resource"         = "true"
      "com.coder.workspace.id"     = data.coder_workspace.me.id
      "com.coder.workspace.name"   = data.coder_workspace.me.name
      "com.coder.user.id"          = data.coder_workspace_owner.me.id
      "com.coder.user.username"    = data.coder_workspace_owner.me.name
    }
    annotations = {
      "com.coder.user.email" = data.coder_workspace_owner.me.email
    }
  }

  spec {
    replicas = 1
    selector {
      match_labels = {
        "app.kubernetes.io/name"     = "coder-workspace"
        "app.kubernetes.io/instance" = "coder-workspace-${data.coder_workspace.me.id}"
        "app.kubernetes.io/part-of"  = "coder"
        "com.coder.resource"         = "true"
        "com.coder.workspace.id"     = data.coder_workspace.me.id
        "com.coder.workspace.name"   = data.coder_workspace.me.name
        "com.coder.user.id"          = data.coder_workspace_owner.me.id
        "com.coder.user.username"    = data.coder_workspace_owner.me.name
      }
    }
    strategy {
      type = "Recreate"
    }

    template {
      metadata {
        labels = {
          "app.kubernetes.io/name"     = "coder-workspace"
          "app.kubernetes.io/instance" = "coder-workspace-${data.coder_workspace.me.id}"
          "app.kubernetes.io/part-of"  = "coder"
          "com.coder.resource"         = "true"
          "com.coder.workspace.id"     = data.coder_workspace.me.id
          "com.coder.workspace.name"   = data.coder_workspace.me.name
          "com.coder.user.id"          = data.coder_workspace_owner.me.id
          "com.coder.user.username"    = data.coder_workspace_owner.me.name
        }
      }
      spec {
        security_context {
          run_as_user     = 1000
          fs_group        = 1000
          run_as_non_root = true
        }

        container {
          name              = "dev"
          image             = "harbor.dev.raulstechtips.dev/raulstechtips/coder-python:v1.0.0"
          image_pull_policy = "Always"
          command           = ["sh", "-c", coder_agent.main.init_script]
          security_context {
            run_as_user = "1000"
          }
          env {
            name  = "CODER_AGENT_TOKEN"
            value = coder_agent.main.token
          }
          resources {
            requests = {
              "cpu"    = "30m"
              "memory" = "100Mi"
            }
            limits = {
              "cpu"    = "${data.coder_parameter.cpu.value}m"
              "memory" = "${data.coder_parameter.memory.value}Mi"
            }
          }
          volume_mount {
            mount_path = "/home/coder"
            name       = "home"
            read_only  = false
          }
          # volume_mount {
          #   mount_path = "/etc/zsh-config"
          #   name       = "zsh-config"
          #   read_only  = true
          # }
        }

        volume {
          name = "home"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim.home.metadata.0.name
            read_only  = false
          }
        }

        # volume {
        #   name = "zsh-config"
        #   config_map {
        #     name = kubernetes_config_map.zsh_config.metadata.0.name
        #   }
        # }

        affinity {
          // This affinity attempts to spread out all workspace pods evenly across
          // nodes.
          pod_anti_affinity {
            preferred_during_scheduling_ignored_during_execution {
              weight = 1
              pod_affinity_term {
                topology_key = "kubernetes.io/hostname"
                label_selector {
                  match_expressions {
                    key      = "app.kubernetes.io/name"
                    operator = "In"
                    values   = ["coder-workspace"]
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
