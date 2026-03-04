from django.urls import path
from .views import UserListView, UserRegisterView

urlpatterns = [
    path('list/', UserListView.as_view(), name='user-list'),
    path('register/', UserRegisterView.as_view(), name='user-register'),
]
