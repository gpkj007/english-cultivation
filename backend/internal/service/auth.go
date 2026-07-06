package service

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/golang-jwt/jwt/v5"
	"github.com/jackc/pgx/v5"
	"golang.org/x/crypto/bcrypt"
)

type AuthService struct {
	svc *Service
}

type RegisterRequest struct {
	Phone    string `json:"phone" binding:"required"`
	Password string `json:"password" binding:"required,min=6"`
}

type LoginRequest struct {
	Phone    string `json:"phone" binding:"required"`
	Password string `json:"password" binding:"required"`
}

type AuthResponse struct {
	AccountID string `json:"account_id"`
	Token     string `json:"token"`
	ExpiresAt int64  `json:"expires_at"`
}

func (s *AuthService) Register(req *RegisterRequest) (*AuthResponse, error) {
	hashed, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
	if err != nil {
		return nil, err
	}

	var accountID int64
	err = s.svc.DB.QueryRow(
		context.Background(),
		`INSERT INTO accounts (phone, password_hash) VALUES ($1, $2) RETURNING id`,
		req.Phone, string(hashed),
	).Scan(&accountID)
	if err != nil {
		return nil, errors.New("phone already registered")
	}

	idStr := fmt.Sprintf("%d", accountID)
	token, exp, err := s.generateToken(idStr)
	if err != nil {
		return nil, err
	}

	return &AuthResponse{AccountID: idStr, Token: token, ExpiresAt: exp}, nil
}

func (s *AuthService) Login(req *LoginRequest) (*AuthResponse, error) {
	var accountID int64
	var passwordHash string
	err := s.svc.DB.QueryRow(
		context.Background(),
		`SELECT id, password_hash FROM accounts WHERE phone = $1 AND deleted_at IS NULL`,
		req.Phone,
	).Scan(&accountID, &passwordHash)
	if err != nil {
		if err == pgx.ErrNoRows {
			return nil, errors.New("account not found")
		}
		return nil, err
	}

	if err := bcrypt.CompareHashAndPassword([]byte(passwordHash), []byte(req.Password)); err != nil {
		return nil, errors.New("invalid password")
	}

	idStr := fmt.Sprintf("%d", accountID)
	token, exp, err := s.generateToken(idStr)
	if err != nil {
		return nil, err
	}

	return &AuthResponse{AccountID: idStr, Token: token, ExpiresAt: exp}, nil
}

func (s *AuthService) ValidateToken(tokenString string) (string, error) {
	token, err := jwt.Parse(tokenString, func(token *jwt.Token) (interface{}, error) {
		if _, ok := token.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, errors.New("unexpected signing method")
		}
		return []byte(s.svc.Config.JWT.Secret), nil
	})
	if err != nil {
		return "", err
	}

	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok || !token.Valid {
		return "", errors.New("invalid token")
	}

	accountID, ok := claims["sub"].(string)
	if !ok {
		return "", errors.New("invalid token claims")
	}

	return accountID, nil
}

func (s *AuthService) generateToken(accountID string) (string, int64, error) {
	exp := time.Now().Add(time.Duration(s.svc.Config.JWT.ExpireHours) * time.Hour)
	claims := jwt.MapClaims{
		"sub": accountID,
		"iat": time.Now().Unix(),
		"exp": exp.Unix(),
	}

	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	tokenString, err := token.SignedString([]byte(s.svc.Config.JWT.Secret))
	if err != nil {
		return "", 0, err
	}

	return tokenString, exp.Unix(), nil
}
