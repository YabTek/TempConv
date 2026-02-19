package main

import (
	"context"
	"fmt"
	"log"
	"net"
	"os"

	pb "github.com/tempconv/backend/proto"
	"google.golang.org/grpc"
	"google.golang.org/grpc/reflection"
)

// server is used to implement temperature.TemperatureConverterServer
type server struct {
	pb.UnimplementedTemperatureConverterServer
}

// CelsiusToFahrenheit converts Celsius to Fahrenheit
func (s *server) CelsiusToFahrenheit(ctx context.Context, req *pb.TemperatureRequest) (*pb.TemperatureResponse, error) {
	celsius := req.GetValue()
	fahrenheit := (celsius * 9 / 5) + 32
	
	log.Printf("gRPC: Converting %.2f°C to %.2f°F", celsius, fahrenheit)
	
	return &pb.TemperatureResponse{
		Value: fahrenheit,
		Unit:  "Fahrenheit",
	}, nil
}

// FahrenheitToCelsius converts Fahrenheit to Celsius
func (s *server) FahrenheitToCelsius(ctx context.Context, req *pb.TemperatureRequest) (*pb.TemperatureResponse, error) {
	fahrenheit := req.GetValue()
	celsius := (fahrenheit - 32) * 5 / 9
	
	log.Printf("gRPC: Converting %.2f°F to %.2f°C", fahrenheit, celsius)
	
	return &pb.TemperatureResponse{
		Value: celsius,
		Unit:  "Celsius",
	}, nil
}

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "50051"
	}

	lis, err := net.Listen("tcp", fmt.Sprintf(":%s", port))
	if err != nil {
		log.Fatalf("Failed to listen: %v", err)
	}

	s := grpc.NewServer()
	pb.RegisterTemperatureConverterServer(s, &server{})
	
	// Register reflection service on gRPC server
	reflection.Register(s)

	log.Printf("gRPC server listening at %v", lis.Addr())
	if err := s.Serve(lis); err != nil {
		log.Fatalf("Failed to serve: %v", err)
	}
}
