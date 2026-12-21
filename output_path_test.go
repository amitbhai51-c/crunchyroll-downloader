package main

import (
	"os"
	"path/filepath"
	"testing"
)

func TestResolveDownloadRoot(t *testing.T) {
	if got, err := resolveDownloadRoot("windows", ""); err != nil || got != "D:/Anime" {
		t.Fatalf("Windows root: %q, %v", got, err)
	}
	mount := t.TempDir()
	if got, err := resolveDownloadRoot("linux", mount); err != nil || got != filepath.Join(mount, "Anime") {
		t.Fatalf("Linux root: %q, %v", got, err)
	}
	if _, err := resolveDownloadRoot("linux", filepath.Join(mount, "missing")); err == nil {
		t.Fatal("missing mount must fail")
	}
}

func TestEnsureSeriesDirectory(t *testing.T) {
	root := filepath.Join(t.TempDir(), "Anime")
	got, err := ensureSeriesDirectory(root, "Example Series")
	if err != nil || got != filepath.Join(root, "Example Series") {
		t.Fatalf("series directory: %q, %v", got, err)
	}
	if info, err := os.Stat(got); err != nil || !info.IsDir() {
		t.Fatalf("directory not created: %v", err)
	}
	if _, err := ensureSeriesDirectory(root, "Example Series"); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(root, "Blocked"), []byte("file"), 0600); err != nil {
		t.Fatal(err)
	}
	if _, err := ensureSeriesDirectory(root, "Blocked"); err == nil {
		t.Fatal("expected directory creation failure")
	}
}
