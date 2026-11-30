// internal/transport/http/context.go
package httptransport

import "context"

type ctxKeyUserID struct{}
type ctxKeyUserName struct{}

func WithUser(ctx context.Context, userID, userName string) context.Context {
	ctx = context.WithValue(ctx, ctxKeyUserID{}, userID)
	ctx = context.WithValue(ctx, ctxKeyUserName{}, userName)
	return ctx
}

func UserNameFromContext(ctx context.Context) string {
	if v, ok := ctx.Value(ctxKeyUserName{}).(string); ok {
		return v
	}
	return ""
}