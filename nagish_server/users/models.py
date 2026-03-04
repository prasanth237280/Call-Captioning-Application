from django.db import models
from django.contrib.auth.models import AbstractUser

class CustomUser(AbstractUser):
    # Add extra fields here if needed, e.g. phone, profile_pic, etc.
    phone = models.CharField(max_length=20, blank=True)
    profile_pic = models.URLField(blank=True)