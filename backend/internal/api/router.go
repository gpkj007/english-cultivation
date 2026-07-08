package api

import (
	"github.com/gin-gonic/gin"
	"github.com/english-cultivation/backend/internal/api/handler"
	"github.com/english-cultivation/backend/internal/api/middleware"
	"github.com/english-cultivation/backend/internal/config"
	"github.com/english-cultivation/backend/internal/service"
	"go.uber.org/zap"
)

func NewRouter(svc *service.Service, logger *zap.Logger, cfg *config.Config) *gin.Engine {
	gin.SetMode(cfg.Server.Mode)

	r := gin.New()
	r.Use(middleware.Logger(logger))
	r.Use(middleware.Recovery(logger))
	r.Use(middleware.CORS())

	authH := handler.NewAuthHandler(svc, logger)
	charH := handler.NewCharacterHandler(svc, logger)
	pracH := handler.NewPracticeHandler(svc, logger)

	r.GET("/health", handler.HealthCheck)

	v1 := r.Group("/api/v1")
	{
		auth := v1.Group("/auth")
		{
			auth.POST("/register", authH.Register)
			auth.POST("/login", authH.Login)
		}

		protected := v1.Group("")
		protected.Use(middleware.Auth(svc))
		{
			char := protected.Group("/characters")
			{
				char.POST("", charH.Create)
				char.GET("", charH.List)
				char.GET("/:id", charH.GetDetail)
				char.POST("/:id/activate", charH.Activate)
			}

			prac := protected.Group("/practice")
			{
				prac.POST("/start", pracH.Start)
				prac.GET("/:id/question", pracH.Question)
				prac.POST("/:id/answer", pracH.Answer)
				prac.POST("/:id/finish", pracH.Finish)
			}
		}
	}

	return r
}
