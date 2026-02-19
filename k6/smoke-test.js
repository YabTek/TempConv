import grpc from 'k6/net/grpc';
import { check } from 'k6';

// Smoke test configuration (minimal load)
export const options = {
  vus: 1,           // 1 virtual user
  duration: '30s',  // Run for 30 seconds
};

const client = new grpc.Client();
client.load(['../proto'], 'temperature.proto');

export default function () {
  client.connect('localhost:50051', {
    plaintext: true,
  });

  // Test basic functionality
  const request = { value: 25 };
  const response = client.invoke('temperature.TemperatureConverter/CelsiusToFahrenheit', request);
  
  check(response, {
    'status is OK': (r) => r && r.status === grpc.StatusOK,
    'response has value': (r) => r && r.message && r.message.value === 77,
  });

  client.close();
}
