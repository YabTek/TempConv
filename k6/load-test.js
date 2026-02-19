import grpc from 'k6/net/grpc';
import { check, sleep } from 'k6';

// Test configuration
export const options = {
  stages: [
    { duration: '30s', target: 10 },  // Ramp up to 10 users
    { duration: '1m', target: 50 },   // Ramp up to 50 users
    { duration: '2m', target: 50 },   // Stay at 50 users
    { duration: '30s', target: 100 }, // Ramp up to 100 users
    { duration: '1m', target: 100 },  // Stay at 100 users
    { duration: '30s', target: 0 },   // Ramp down to 0 users
  ],
  thresholds: {
    'grpc_req_duration': ['p(95)<500'],  // 95% of requests should be below 500ms
    'checks': ['rate>0.95'],              // 95% of checks should pass
  },
};

const client = new grpc.Client();
client.load(['../proto'], 'temperature.proto');

export default function () {
  // Connect to the gRPC server
  client.connect('localhost:50051', {
    plaintext: true,
  });

  // Test Celsius to Fahrenheit conversion
  const celsiusRequest = {
    value: Math.random() * 100,  // Random temperature between 0 and 100
  };

  let response = client.invoke('temperature.TemperatureConverter/CelsiusToFahrenheit', celsiusRequest);
  
  check(response, {
    'celsius to fahrenheit status is OK': (r) => r && r.status === grpc.StatusOK,
    'celsius to fahrenheit has value': (r) => r && r.message && r.message.value !== undefined,
  });

  sleep(1);

  // Test Fahrenheit to Celsius conversion
  const fahrenheitRequest = {
    value: Math.random() * 212,  // Random temperature between 0 and 212
  };

  response = client.invoke('temperature.TemperatureConverter/FahrenheitToCelsius', fahrenheitRequest);
  
  check(response, {
    'fahrenheit to celsius status is OK': (r) => r && r.status === grpc.StatusOK,
    'fahrenheit to celsius has value': (r) => r && r.message && r.message.value !== undefined,
  });

  sleep(1);

  client.close();
}

export function handleSummary(data) {
  return {
    'summary.json': JSON.stringify(data),
    'stdout': textSummary(data, { indent: ' ', enableColors: true }),
  };
}
