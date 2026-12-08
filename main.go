package main

import (
	"log"
	"net/http"
	"net/http/httputil"
	"net/url"
	"os"
	"strings"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	wsPath := os.Getenv("WS_PATH")
	if wsPath == "" {
		wsPath = "/stream-b33da25e"
	}
	if !strings.HasPrefix(wsPath, "/") {
		wsPath = "/" + wsPath
	}
	target, _ := url.Parse("http://127.0.0.1:10000")
	proxy := httputil.NewSingleHostReverseProxy(target)
	mux := http.NewServeMux()
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path == wsPath {
			proxy.ServeHTTP(w, r)
			return
		}
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("<!doctype html><html><head><title>Welcome</title></head><body><h1>Welcome</h1><p>Site is running.</p></body></html>"))
	})
	log.Printf("front listening on :%s ws=%s", port, wsPath)
	log.Fatal(http.ListenAndServe("0.0.0.0:"+port, mux))
}
