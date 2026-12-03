# Lone Wolf Bug Bounty — GitHub Codespaces

Senjata bug bounty bos, di GitHub Codespaces (opsi pertama, yang resmi).

## Spek yang diminta
- **Machine: 4 core / 16 GB RAM / 64 GB storage** — di-setting di `.devcontainer/devcontainer.json` (`hostRequirements`).
- Free allowance akun GitHub Free: 120 core-hours/bulan = **30 jam** di mesin 4-core ini. Lewat dari itu bayar $0.36/jam (4-core).
- Sesi max 12 jam, idle 30 menit auto-mati. Bukan server 24 jam — buat garap, lalu stop.

## Cara pakai (bos yang lakukan, karena butuh akun GitHub bos)
1. Buat repo baru di GitHub (private, biar tools + target nggak kelihatan orang).
2. Upload / push folder ini ke repo itu (`git push`).
3. Di GitHub, buka repo → tombol hijau **Code → Codespaces → Create codespace on main**.
4. Pilih machine **4-core / 16 GB** kalau ditanya. Tunggu `setup-bugbounty.sh` selesai (pertama kali agak lama, pip + npm + go install).
5. Di terminal Codespace, cek: `garak --version`, `promptfoo --version`, `nuclei -version`.

## Senjata yang di-install
Prioritas 6 (sudah terverifikasi jalan di VM 2 Des 2026):
- **Strix 1.8.0** — pentest agent, butuh Docker + LLM key
- **Shannon 3.7.0** — white-box scanner, butuh Docker + BYOK
- **PentestGPT 1.0.0** — `pentestgpt-legacy` (bisa Ollama lokal) / `pentestgpt-agent`
- **promptfoo 0.126.0** — LLM red-team / eval
- **garak 0.17.1** — "nmap for LLMs", 190+ probe
- **PyRIT 1.2.1** — multi-turn adaptive attacks

Plus: **Nuclei** (latest), **Semgrep**, **Ollama** (model lokal kecil, misal qwen3:0.6b — jangan 7B di 16 GB kalau sambil jalanin tool lain).

## Kunci API — jangan pernah commit
```bash
export OPENAI_API_KEY="..."
# atau ANTHROPIC_API_KEY
```
Masukkan di terminal Codespace / GitHub Codespaces Secrets, bukan di file repo.

## Catatan
- Codespaces ini **bukan** VPS 24 jam. Kalau butuh jalan terus (misal pantau Enclaus), tetap pakai VPS berbayar / VM ini.
- Jangan pakai buat mining atau jalanin server nonstop — bisa kena suspend GitHub.
- Skill bug bounty (85 skill BugHunter + bitget-wallet) ada di VM ini, bukan di Codespaces — Codespaces ini cuma mesin + tool-nya.
