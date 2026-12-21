package main

import (
	"fmt"
	"os"
	"path/filepath"
	"runtime"
)

// downloadRoot is independent of the working directory and launcher.
func downloadRoot() (string, error) {
	return resolveDownloadRoot(runtime.GOOS, "/mnt/d")
}

func resolveDownloadRoot(goos, linuxDrive string) (string, error) {
	switch goos {
	case "windows":
		return "D:/Anime", nil
	case "linux":
		// A Linux build under WSL accesses the Windows D: drive here.
		info, err := os.Stat(linuxDrive)
		if err != nil || !info.IsDir() {
			return "", fmt.Errorf("Windows D: drive is unavailable at %s; mount it before downloading", linuxDrive)
		}
		return filepath.Join(linuxDrive, "Anime"), nil
	default:
		return "", fmt.Errorf("D:/Anime is not available on %s", goos)
	}
}

func ensureSeriesDirectory(root, series string) (string, error) {
	if series == "" || series == "." || series == ".." {
		series = "Unknown"
	}
	dir := filepath.Join(root, series)
	if err := os.MkdirAll(dir, 0755); err != nil {
		return "", fmt.Errorf("cannot create download directory %q: %w", dir, err)
	}
	return dir, nil
}
