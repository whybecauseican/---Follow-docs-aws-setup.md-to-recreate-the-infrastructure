"""
Simplified Python/Flask Application
This is a rebuild of the original application for portfolio purposes
"""

from flask import Flask, jsonify, request
from flask_cors import CORS
import os
from datetime import datetime

app = Flask(__name__)
CORS(app)

# Configuration
PORT = int(os.environ.get('PORT', 8000))
ENV = os.environ.get('APP_ENV', 'development')

# In-memory data store (replace with database in production)
users = [
    {'id': 1, 'name': 'John Doe', 'email': 'john@example.com'},
    {'id': 2, 'name': 'Jane Smith', 'email': 'jane@example.com'}
]

# Routes

@app.route('/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        'status': 'ok',
        'timestamp': datetime.utcnow().isoformat(),
        'environment': ENV
    }), 200

@app.route('/api/users', methods=['GET'])
def get_users():
    """Get all users"""
    try:
        return jsonify({
            'success': True,
            'data': users,
            'count': len(users)
        }), 200
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/api/users/<int:user_id>', methods=['GET'])
def get_user(user_id):
    """Get user by ID"""
    try:
        user = next((u for u in users if u['id'] == user_id), None)
        
        if not user:
            return jsonify({
                'success': False,
                'error': 'User not found'
            }), 404
        
        return jsonify({
            'success': True,
            'data': user
        }), 200
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/api/users', methods=['POST'])
def create_user():
    """Create new user"""
    try:
        data = request.get_json()
        
        if not data or not data.get('name') or not data.get('email'):
            return jsonify({
                'success': False,
                'error': 'Name and email are required'
            }), 400
        
        new_id = max([u['id'] for u in users], default=0) + 1
        new_user = {
            'id': new_id,
            'name': data['name'],
            'email': data['email']
        }
        
        users.append(new_user)
        
        return jsonify({
            'success': True,
            'data': new_user
        }), 201
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/api/users/<int:user_id>', methods=['PUT'])
def update_user(user_id):
    """Update user"""
    try:
        user = next((u for u in users if u['id'] == user_id), None)
        
        if not user:
            return jsonify({
                'success': False,
                'error': 'User not found'
            }), 404
        
        data = request.get_json()
        if data.get('name'):
            user['name'] = data['name']
        if data.get('email'):
            user['email'] = data['email']
        
        return jsonify({
            'success': True,
            'data': user
        }), 200
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/api/users/<int:user_id>', methods=['DELETE'])
def delete_user(user_id):
    """Delete user"""
    try:
        user_index = next((i for i, u in enumerate(users) if u['id'] == user_id), None)
        
        if user_index is None:
            return jsonify({
                'success': False,
                'error': 'User not found'
            }), 404
        
        users.pop(user_index)
        
        return jsonify({
            'success': True,
            'message': 'User deleted successfully'
        }), 200
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/', methods=['GET'])
def index():
    """Root endpoint"""
    return jsonify({
        'message': 'Welcome to AWS Project API',
        'version': '1.0.0',
        'endpoints': {
            'health': '/health',
            'users': '/api/users'
        }
    }), 200

@app.errorhandler(404)
def not_found(error):
    """404 handler"""
    return jsonify({
        'success': False,
        'error': 'Route not found'
    }), 404

@app.errorhandler(500)
def internal_error(error):
    """500 handler"""
    return jsonify({
        'success': False,
        'error': 'Internal server error'
    }), 500

if __name__ == '__main__':
    print(f'Server is running on port {PORT}')
    print(f'Environment: {ENV}')
    print(f'Health check: http://localhost:{PORT}/health')
    app.run(host='0.0.0.0', port=PORT, debug=(ENV == 'development'))

