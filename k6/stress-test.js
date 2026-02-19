import grpc from 'k6/net/grpc';
import { check } from 'k6';

// Stress test configuration (high load)
export const options = {
  stages: [
    { duration: '1m', target: 100 },   // Ramp up to 100 users
    { duration: '3m', target: 200 },   // Ramp up to 200 users
    { duration: '2m', target: 300 },   // Ramp up to 300 users
    { duration: '1m', target: 0 },     // Ramp down to 0 users
  ],
};

const client = new grpc.Client();
client.load(['../proto'], 'temperature.proto');

export default function () {
  client.connect('localhost:50051', {
    plaintext: true,
  });

  const request = {
    value: Math.random() * 100,
  };

  const response = client.invoke('temperature.TemperatureConverter/CelsiusToFahrenheit', request);
  
  check(response, {
    'status is OK': (r) => r && r.status === grpc.StatusOK,
  });

  client.close();
}
