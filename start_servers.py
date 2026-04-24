#!/usr/bin/env python3
"""
Startup script for DBPs Deep Learning Platform
Starts both backend (port 8310) and frontend (port 110) servers
"""

import subprocess
import sys
import time
import os
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent

def start_backend():
    """Start Flask backend server on port 8310"""
    print("🚀 Starting Backend Server on port 8310...")
    backend_dir = REPO_ROOT / "data-analysis-on-DBPs"
    backend_script = backend_dir / "backend_server.py"

    if not backend_script.exists():
        print(f"❌ Backend script not found: {backend_script}")
        return None

    process = subprocess.Popen(
        [sys.executable, str(backend_script), "--port", "310"],
        cwd=str(backend_dir),
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        bufsize=1
    )

    # Wait a moment for server to start
    time.sleep(2)

    if process.poll() is not None:
        print("❌ Backend server failed to start")
        stdout, _ = process.communicate()
        print(stdout)
        return None

    print("✅ Backend server started successfully!")
    return process

def start_frontend():
    """Start Electron frontend on port 110"""
    print("🚀 Starting Frontend Server on port 110...")
    frontend_dir = REPO_ROOT / "timeseries-frontend"

    if not frontend_dir.exists():
        print(f"❌ Frontend directory not found: {frontend_dir}")
        return None

    # Check if node_modules exists
    node_modules = frontend_dir / "node_modules"
    if not node_modules.exists():
        print("⚠️  Node modules not found. Please run 'yarn install' first.")
        return None

    process = subprocess.Popen(
        ["yarn", "dev"],
        cwd=str(frontend_dir),
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        bufsize=1
    )

    # Wait a moment for server to start
    time.sleep(3)

    if process.poll() is not None:
        print("❌ Frontend server failed to start")
        stdout, _ = process.communicate()
        print(stdout)
        return None

    print("✅ Frontend server started successfully!")
    return process

def stream_output(process, prefix):
    """Stream output from a process with a prefix"""
    for line in process.stdout:
        print(f"[{prefix}] {line}", end='')

def main():
    """Main entry point"""
    print("=" * 60)
    print("DBPs Deep Learning Platform - Server Startup")
    print("=" * 60)
    print()

    # Start backend
    backend_process = start_backend()
    if not backend_process:
        print("\n❌ Failed to start backend server. Exiting.")
        return 1

    print()

    # Start frontend
    frontend_process = start_frontend()
    if not frontend_process:
        print("\n❌ Failed to start frontend server. Exiting.")
        backend_process.terminate()
        return 1

    print()
    print("=" * 60)
    print("✅ All servers started successfully!")
    print("=" * 60)
    print()
    print("📊 Backend API: http://localhost:5555")
    print("🖥️  Frontend App: http://localhost:5173")
    print()
    print("Press Ctrl+C to stop all servers")
    print()

    try:
        # Stream output from both processes
        import threading

        backend_thread = threading.Thread(target=stream_output, args=(backend_process, "BACKEND"))
        frontend_thread = threading.Thread(target=stream_output, args=(frontend_process, "FRONTEND"))

        backend_thread.daemon = True
        frontend_thread.daemon = True

        backend_thread.start()
        frontend_thread.start()

        # Wait for processes to complete
        while True:
            backend_status = backend_process.poll()
            frontend_status = frontend_process.poll()

            if backend_status is not None:
                print(f"\n❌ Backend server exited with code {backend_status}")
                frontend_process.terminate()
                break

            if frontend_status is not None:
                print(f"\n❌ Frontend server exited with code {frontend_status}")
                backend_process.terminate()
                break

            time.sleep(1)

    except KeyboardInterrupt:
        print("\n\n🛑 Shutting down servers...")
        backend_process.terminate()
        frontend_process.terminate()
        time.sleep(1)
        print("✅ Servers stopped")

    return 0

if __name__ == "__main__":
    sys.exit(main())
