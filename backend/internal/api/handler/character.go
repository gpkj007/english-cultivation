package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/english-cultivation/backend/internal/service"
	"go.uber.org/zap"
)

type CharacterHandler struct {
	svc *service.Service
	log *zap.Logger
}

func NewCharacterHandler(svc *service.Service, log *zap.Logger) *CharacterHandler {
	return &CharacterHandler{svc: svc, log: log}
}

func (h *CharacterHandler) Create(c *gin.Context) {
	accountID := c.GetString("account_id")

	var req service.CreateCharacterRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	resp, err := h.svc.Character.Create(accountID, &req)
	if err != nil {
		h.log.Error("create character failed", zap.Error(err))
		c.JSON(http.StatusInternalServerError, gin.H{"error": "create failed"})
		return
	}

	c.JSON(http.StatusCreated, resp)
}

func (h *CharacterHandler) List(c *gin.Context) {
	accountID := c.GetString("account_id")

	characters, err := h.svc.Character.List(accountID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "list failed"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"characters": characters})
}

func (h *CharacterHandler) GetDetail(c *gin.Context) {
	accountID := c.GetString("account_id")
	charID := c.Param("id")

	detail, err := h.svc.Character.GetDetail(charID, accountID)
	if err != nil {
		h.log.Error("get character detail failed", zap.Error(err))
		c.JSON(http.StatusNotFound, gin.H{"error": "character not found"})
		return
	}

	c.JSON(http.StatusOK, detail)
}

func (h *CharacterHandler) Activate(c *gin.Context) {
	accountID := c.GetString("account_id")
	charID := c.Param("id")

	if err := h.svc.Character.Activate(charID, accountID); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "activate failed"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"status": "ok"})
}
