package handler

import (
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"
	"github.com/english-cultivation/backend/internal/service"
	"go.uber.org/zap"
)

type PracticeHandler struct {
	svc *service.Service
	log *zap.Logger
}

func NewPracticeHandler(svc *service.Service, log *zap.Logger) *PracticeHandler {
	return &PracticeHandler{svc: svc, log: log}
}

func (h *PracticeHandler) Start(c *gin.Context) {
	accountID := c.GetString("account_id")

	var req struct {
		CharacterID string `json:"character_id" binding:"required"`
		PracticeType int   `json:"practice_type" binding:"min=1,max=6"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	if err := h.svc.Character.Activate(req.CharacterID, accountID); err != nil {
		h.log.Error("verify character ownership failed", zap.Error(err))
		c.JSON(http.StatusForbidden, gin.H{"error": "character not owned"})
		return
	}

	resp, err := h.svc.Practice.Start(req.CharacterID, req.PracticeType)
	if err != nil {
		h.log.Error("start practice failed", zap.Error(err))
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, resp)
}

func (h *PracticeHandler) Question(c *gin.Context) {
	idStr := c.Param("id")
	sessionID, err := strconv.ParseInt(idStr, 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid session id"})
		return
	}

	charID := c.Query("character_id")
	if charID == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "character_id required"})
		return
	}

	q, err := h.svc.Practice.NextQuestion(sessionID, charID)
	if err != nil {
		h.log.Error("next question failed", zap.Error(err))
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, q)
}

func (h *PracticeHandler) Answer(c *gin.Context) {
	idStr := c.Param("id")
	sessionID, err := strconv.ParseInt(idStr, 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid session id"})
		return
	}

	var req struct {
		CharacterID string `json:"character_id" binding:"required"`
		VocabID     int64  `json:"vocab_id" binding:"required"`
		ChoiceIdx   int    `json:"choice_idx" binding:"min=0,max=3"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	resp, err := h.svc.Practice.SubmitAnswer(sessionID, req.CharacterID, req.VocabID, req.ChoiceIdx)
	if err != nil {
		h.log.Error("submit answer failed", zap.Error(err))
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, resp)
}

func (h *PracticeHandler) Finish(c *gin.Context) {
	idStr := c.Param("id")
	sessionID, err := strconv.ParseInt(idStr, 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid session id"})
		return
	}

	var req struct {
		CharacterID string `json:"character_id" binding:"required"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	resp, err := h.svc.Practice.Finish(sessionID, req.CharacterID)
	if err != nil {
		h.log.Error("finish practice failed", zap.Error(err))
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, resp)
}
