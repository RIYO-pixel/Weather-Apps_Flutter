from flask import Flask, jsonify, request
import requests
from flask_cors import CORS

app = Flask(__name__)
CORS(app)  # Enable CORS to allow Flutter requests

# OpenWeatherMap API Key
API_KEY = '45230a07f561659a6755c420d960aa10'

@app.route('/weather', methods=['GET'])
def get_weather():
    # Get the 'city' parameter from the request
    city = request.args.get('city')
    
    if not city:
        return jsonify({'error': 'City not provided'}), 400

    # OpenWeatherMap API call with city
    url = f'http://api.openweathermap.org/data/2.5/weather?q={city}&appid={API_KEY}&units=metric'
    response = requests.get(url)

    # Check if the request was successful
    if response.status_code != 200:
        return jsonify({'error': 'Unable to fetch weather data'}), response.status_code

    # Parse the response JSON data
    data = response.json()
    weather_info = {
        'city': data['name'],
        'temperature': data['main']['temp'],
        'description': data['weather'][0]['description'],
        'icon': data['weather'][0]['icon']
    }

    return jsonify(weather_info)

if __name__ == '__main__':
    # Run the Flask app on port 5000
    app.run(debug=True)
