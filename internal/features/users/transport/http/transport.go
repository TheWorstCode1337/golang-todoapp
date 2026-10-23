package users_transport_http

type UsersHTTPHandler struct {
	userService UsersService
}

type UsersService interface {
}

func NewUserHTTPHabdler(userService UsersService) *UsersHTTPHandler {
	return &UsersHTTPHandler{
		userService: userService,
	}
}
