class ApiConfig {
  // Change this to match your FastAPI server URL
  // For local development, FastAPI typically runs on port 8000
  static const String baseUrl = 'http://localhost:8000';
  
  // Alternative: Use environment variable for different environments
  // static const String baseUrl = String.fromEnvironment(
  //   'API_BASE_URL',
  //   defaultValue: 'http://localhost:8000',
  // );
}



