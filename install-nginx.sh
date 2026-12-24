#!/bin/bash
set -e

echo "Updating package index..."
sudo apt-get update -y

echo "Installing Nginx..."
sudo apt-get install -y nginx

echo "Enabling and starting Nginx service..."
sudo systemctl enable nginx
sudo systemctl start nginx

echo "Deploying custom landing page..."
sudo tee /var/www/html/index.html > /dev/null <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Project 03 | Azure Linux VM + Nginx</title>
  <style>
    body {
      background: #0f172a;
      color: #e2e8f0;
      font-family: system-ui, -apple-system, sans-serif;
      display: flex;
      align-items: center;
      justify-content: center;
      min-height: 100vh;
      margin: 0;
    }
    .card {
      background: #1e293b;
      border: 1px solid #334155;
      border-radius: 12px;
      padding: 2rem;
      max-width: 540px;
    }
    .badge {
      display: inline-block;
      font-size: 0.75rem;
      font-weight: 600;
      text-transform: uppercase;
      color: #38bdf8;
      background: rgba(56, 189, 248, 0.12);
      padding: 0.3rem 0.65rem;
      border-radius: 999px;
      margin-bottom: 1rem;
    }
    code { color: #38bdf8; }
  </style>
</head>
<body>
  <div class="card">
    <span class="badge">Project 03 • IaaS & Azure CLI</span>
    <h1>Nginx Running on Ubuntu Linux VM</h1>
    <p>Provisioned via <code>az vm create</code>, secured with SSH keys and NSG rules, and configured automatically using a Bash script.</p>
  </div>
</body>
</html>
EOF

echo "Done! Nginx status:"
sudo systemctl is-active nginx