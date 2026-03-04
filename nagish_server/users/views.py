from rest_framework import generics
from .models import CustomUser
from .serializers import CustomUserSerializer

# List all users (for admin/testing)
class UserListView(generics.ListAPIView):
	queryset = CustomUser.objects.all()
	serializer_class = CustomUserSerializer

# Register a new user
class UserRegisterView(generics.CreateAPIView):
	queryset = CustomUser.objects.all()
	serializer_class = CustomUserSerializer
