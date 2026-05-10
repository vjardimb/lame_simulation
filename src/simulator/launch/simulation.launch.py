from launch import LaunchDescription
from launch.launch_description_sources import PythonLaunchDescriptionSource
from ament_index_python.packages import get_package_share_directory
from launch.substitutions import LaunchConfiguration
from launch.actions import DeclareLaunchArgument, OpaqueFunction, ExecuteProcess, IncludeLaunchDescription
from launch_ros.actions import Node
import os


def launch_setup(context, *args, **kwargs):
    headless_arg = context.perform_substitution(LaunchConfiguration('HEADLESS'))
    px4_sim_model_arg = context.perform_substitution(LaunchConfiguration('PX4_SIM_MODEL'))
    px4_gz_world_arg = context.perform_substitution(LaunchConfiguration('PX4_GZ_WORLD'))

    # Get the directory of the current script
    current_script_dir = os.path.dirname(os.path.abspath(__file__))

    # Specify the path to the RViz configuration file relative to the current script
    rviz_config_file = os.path.join(current_script_dir, "../", "rviz", "default.rviz")
    plotjug_config_file = os.path.join(current_script_dir, "../", "plotjuggler", "default.xml")

    # Launch parameters
    VEHICLE_PX4_GZ_MODEL_POSE  = "2.0,1.0,1.0,0.0,0.0,0.0"

    rviz2 = Node(
        package="rviz2",
        executable="rviz2",
        name="rviz2",
        arguments=["-d", rviz_config_file],
        output="screen"
    )

    plotjuggler_node = Node(
        package='plotjuggler',
        executable='plotjuggler',
        arguments=[
          '--layout', plotjug_config_file,
        ],
    )

    keyboard = Node(
        package="keyboard",
        executable="keyboard",
        name="keyboard_parser"
    )

    px4_gz_sim = ExecuteProcess(
        cmd=[
            [
                "PX4_SYS_AUTOSTART=4001 PX4_GZ_WORLD=",
                px4_gz_world_arg, 
                " PX4_GZ_MODEL=", 
                px4_sim_model_arg,
                f' PX4_GZ_MODEL_POSE={VEHICLE_PX4_GZ_MODEL_POSE}',
                ' HEADLESS=1' if int(headless_arg) == 1  else '',
                " ./build/px4_sitl_default/bin/px4", 
            ]
        ],
        cwd=os.path.expanduser(os.getenv('PX4_AUTOPILOT_DIR')),
        shell=True
    )

    px4_ros_bridge = IncludeLaunchDescription(
        PythonLaunchDescriptionSource(
            os.path.join(get_package_share_directory('px4_ros_bridge'), 'launch', 'px4_ros_bridge.launch.py')
        )
    )
    xrce_agent = ExecuteProcess(
        cmd=[
                'MicroXRCEAgent',
                'udp4',
                '-p', 
                '8888'
            ],
        shell=False
    )

    controller_dir = get_package_share_directory('lame_controller')
    launcher_path = os.path.join(controller_dir, "launch", "lame_follower_py.launch.py")


    lame_follower_launcher = IncludeLaunchDescription(
        PythonLaunchDescriptionSource(
            launcher_path
        )
    )

    return [
        rviz2,
        plotjuggler_node,
        keyboard,
        px4_gz_sim,
        xrce_agent,
        px4_ros_bridge,
        # lame_follower_launcher
    ]

def generate_launch_description():
    declared_arguments = []
    declared_arguments.append(
        DeclareLaunchArgument(
            "HEADLESS",
            default_value="0",
            description="Choose not to render the gazebo graphical interface."
        )
    )

    declared_arguments.append(
        DeclareLaunchArgument(
            "PX4_SIM_MODEL",
            default_value="x500",
            description="Specify the simulation model (vehicle)."
        )
    )

    declared_arguments.append(
        DeclareLaunchArgument(
            "PX4_GZ_WORLD",
            default_value="default",
            description="Specify the simulation world."
        )
    )
    
    return LaunchDescription(declared_arguments + [OpaqueFunction(function=launch_setup)])