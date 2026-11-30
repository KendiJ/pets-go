package httpclient

import (
	"context"
	"fmt"
	"io"
	"net"
	"net/http"
	"time"
)

type ImageVerifier struct {
	client *http.Client
}

func NewImageVerifier() *ImageVerifier {
	transport := &http.Transport{
		Proxy: http.ProxyFromEnvironment,
		DialContext: (&net.Dialer{
			Timeout:   5 * time.Second,
			KeepAlive: 30 * time.Second,
		}).DialContext,
		ForceAttemptHTTP2:     true,
		MaxIdleConns:          100,
		MaxIdleConnsPerHost:   20,
		IdleConnTimeout:       90 * time.Second,
		TLSHandshakeTimeout:   5 * time.Second,
		ExpectContinueTimeout: 1 * time.Second,
	}

	return &ImageVerifier{
		client: &http.Client{
			Transport: transport,
			Timeout:   8 * time.Second,
		},
	}
}

// VerifyImageURL checks if an Unsplash image URL is reachable while respecting context cancellation.
func (v *ImageVerifier) VerifyImageURL(ctx context.Context, imageURL string) (bool, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodHead, imageURL, nil)
	if err != nil {
		return false, fmt.Errorf("create head request: %w", err)
	}
	req.Header.Set("User-Agent", "PetHub-Backend/1.0")

	resp, err := v.client.Do(req)
	if err != nil {
		return false, fmt.Errorf("execute head request: %w", err)
	}
	defer func() {
		_, _ = io.Copy(io.Discard, resp.Body)
		_ = resp.Body.Close()
	}()

	return resp.StatusCode >= 200 && resp.StatusCode < 400, nil
}